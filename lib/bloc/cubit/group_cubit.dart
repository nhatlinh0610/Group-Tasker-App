import '../../../index.dart';

class GroupManagerCubit extends Cubit<GroupManagerState> {
  final GroupManagerRepository _groupRepository;
  StreamSubscription<List<GroupManager>>? _projectSubscription;
  bool _shouldKeepStreamAlive = false;

  GroupManagerCubit({required GroupManagerRepository groupRepository})
    : _groupRepository = groupRepository,
      super(GroupManagerInitial());

  bool get manageRole {
    // Kiểm tra nếu state là ProjectManagerDetailLoaded
    if (state is GroupManagerDetailLoaded) {
      final groupManager = (state as GroupManagerDetailLoaded).groupManager;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;
      return groupManager.groupOwnerId == user.uid;
    } else {
      return false;
    }
  }

  User get currentUser {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập');
    return user;
  }

  @override
  Future<void> close() {
    _projectSubscription?.cancel();
    return super.close();
  }

  /// Tải danh sách project với option keep alive
  Future<void> loadGroupList({bool keepAlive = false}) async {
    _shouldKeepStreamAlive = keepAlive;
    try {
      emit(const GroupManagerLoading(message: 'Đang tải danh sách...'));
      _projectSubscription?.cancel();
      // Lắng nghe stream từ repository
      _projectSubscription = _groupRepository.getUserGroupsStream().listen(
        (projectList) {
          emit(GroupManagerLoaded(groupManager: projectList));
        },
        onError: (error) {
          emit(GroupManagerError(message: error.toString()));
        },
      );
    } catch (e) {
      emit(GroupManagerError(message: 'Lỗi tải danh sách: $e'));
    }
  }

  Future<void> createProjectManager({required String name, required BuildContext context}) async {
    final user = currentUser; // Đã emit error trong getter currentUser
    final group = GroupManager(name: name, createdAt: DateTime.now(), groupOwnerId: user.uid);
    final currentList = state;
    try {
      emit(const GroupManagerLoading(message: 'Đang tạo nhóm...'));

      // 1 biến tạm để nhận ProjectManager đã có id
      GroupManager? groupManager;
      await _groupRepository.createGroup(
        group,
        context,
        onCreated: (newId) {
          groupManager = group.copyWith(id: newId);
        },
      );

      if (groupManager == null) {
        emit(const GroupManagerError(message: 'Không lấy được ID nhóm mới'));
        return;
      }

      // 2. Cập nhật state với đối tượng created (có id)
      if (currentList is GroupManagerLoaded) {
        final updatedList = [...currentList.groupManager, groupManager!];
        emit(GroupManagerLoaded(groupManager: updatedList));
      } else {
        emit(GroupManagerDetailLoaded(groupManager: groupManager!, manageRole: manageRole, currentUser: user));
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi tạo nhóm: $e';
      emit(GroupManagerError(message: errorMessage));
    }
  }

  Future<void> deleteProjectManager(GroupManager projectManager, BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        emit(const GroupManagerError(message: 'Người dùng chưa đăng nhập'));
        return;
      }

      // Kiểm tra quyền xóa: chỉ owner mới được phép
      if (projectManager.groupOwnerId != user.uid) {
        final msg = '🚫 Bạn không có quyền xóa nhóm này vì không phải người tạo.';
        emit(GroupManagerError(message: msg));
        return;
      }
      final previousState = state;

      final bool isConfirmed = await DialogHelper.showDeleteConfirmation(
        context: context,
        itemDescription: 'Nhóm ${projectManager.name}',
      );
      if (isConfirmed) {
        emit(const GroupManagerLoading(message: 'Đang xóa nhóm...'));
        // await _groupRepository.deleteProjectManager(projectManager);
        if (previousState is GroupManagerLoaded) {
          final updatedList =
              previousState.groupManager.where((group) => group.toString() != projectManager.id).toList();
          emit(GroupManagerLoaded(groupManager: updatedList));
        } else if (previousState is GroupManagerDetailLoaded) {
          emit(GroupManagerDeleted(projectManagerId: projectManager.id!));
        }
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi xóa nhóm: $e';
      emit(GroupManagerError(message: errorMessage));
    }
  }

  Future<void> readProjectManagerDetail({required String groupId}) async {
    try {
      emit(const GroupManagerLoading(message: 'Đang tải chi tiết nhóm...'));

      final projectManager = await _groupRepository.getGroupById(groupId: groupId);

      if (projectManager == GroupManager.empty()) {
        emit(GroupManagerError(message: 'Không tìm thấy nhóm với ID: $groupId'));
        return;
      }

      final user = currentUser; // Đã emit error trong getter currentUser

      emit(GroupManagerDetailLoaded(groupManager: projectManager, manageRole: manageRole, currentUser: user));
    } catch (e) {
      final errorMessage = 'Lỗi khi tải chi tiết nhóm: $e';
      emit(GroupManagerError(message: errorMessage));
    }
  }

  Future<void> updateProjectManager(GroupManager groupManager) async {
    try {
      emit(const GroupManagerLoading(message: 'Đang cập nhật nhóm...'));

      await _groupRepository.updateGroupWithModel(groupManager);

      final user = currentUser;
      if (user == null) return; // Đã emit error trong getter currentUser

      // ✅ Sau khi update xong, emit state mới với group đã cập nhật
      emit(GroupManagerDetailLoaded(groupManager: groupManager, manageRole: manageRole, currentUser: user));
    } catch (e) {
      emit(GroupManagerError(message: 'Lỗi khi cập nhật nhóm: $e'));
    }
  }

  Future<void> refreshCurrentProjectManager() async {
    if (state is GroupManagerDetailLoaded) {
      final currentProjectManager = (state as GroupManagerDetailLoaded).groupManager;
      await readProjectManagerDetail(groupId: currentProjectManager.id!);
    }
  }

  Future<void> uploadDocument({
    required File selectedFile,
    required String staffId,
    required String taskId,
    required GroupManager projectManager,
    required CloudinaryService cloudinary,
  }) async {
    try {
      // Phát tín hiệu bắt đầu upload
      emit(const GroupManagerLoading(message: 'Đang tải lên tài liệu...'));

      final result = await cloudinary.uploadToCloudinary(selectedFile, staffId, taskId);

      if (result['secure_url'] == null || result['public_id'] == null) {
        emit(const GroupManagerError(message: 'Tải lên thất bại. Vui lòng thử lại.'));
        return;
      }

      final newAssignments =
          projectManager.assignmentList.map((assignment) {
            if (assignment.memberId == staffId && assignment.taskId == taskId) {
              return assignment.copyWith(
                documentUrls: result['secure_url'],
                publicId: result['public_id'],
                status: TaskStatus.completed,
                submittedAt: DateTime.now(),
              );
            }
            return assignment;
          }).toList();

      final newProjectManager = projectManager.copyWith(assignmentList: newAssignments);

      await updateProjectManager(newProjectManager);

      final user = currentUser;

      // Phát tín hiệu upload thành công
      emit(GroupManagerDetailLoaded(groupManager: newProjectManager, manageRole: manageRole, currentUser: user));
    } catch (e) {
      emit(const GroupManagerError(message: 'Tải lên thất bại. Vui lòng thử lại.'));
    }
  }

  Future<void> deleteDocument({
    required String publicId,
    required GroupManager projectManager,
    required CloudinaryService cloudinary,
  }) async {
    try {
      final previousProjectManager = projectManager;
      emit(const GroupManagerLoading(message: 'Đang xóa tài liệu...'));

      final result = await cloudinary.deleteFile(publicId);
      if (result == true) {
        final newAssignments =
            projectManager.assignmentList.map((assignment) {
              if (assignment.publicId == publicId) {
                return assignment.copyWith(
                  documentUrls: '',
                  publicId: '',
                  status: TaskStatus.inProgress,
                  submittedAt: null,
                );
              }
              return assignment;
            }).toList();

        final user = currentUser;
        if (user == null) return; // Đã emit error trong getter currentUser

        emit(
          GroupManagerDetailLoaded(
            groupManager: projectManager.copyWith(assignmentList: newAssignments),
            manageRole: manageRole,
            currentUser: user,
          ),
        );
      } else {
        emit(const GroupManagerError(message: 'Xóa tài liệu thất bại. Vui lòng thử lại.'));

        final user = currentUser;
        if (user == null) return; // Đã emit error trong getter currentUser

        emit(GroupManagerDetailLoaded(groupManager: previousProjectManager, manageRole: manageRole, currentUser: user));
        return;
      }
    } catch (e) {
      emit(GroupManagerError(message: 'Lỗi khi xóa tài liệu: $e'));
    }
  }
}
