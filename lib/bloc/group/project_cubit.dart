import '../../../index.dart';

class ProjectManagerCubit extends Cubit<ProjectManagerState> {
  final ProjectManagerRepository _groupRepository;

  ProjectManagerCubit({required ProjectManagerRepository groupRepository})
    : _groupRepository = groupRepository,
      super(ProjectManagerInitial());

  Future<void> readAll() async {
    try {
      emit(ProjectManagerLoading(message: 'Đang tải danh sách nhóm...'));
      final groups = await _groupRepository.getMyProjectManagers();
      emit(ProjectManagerLoaded(projectManager: groups));
      print('Reading all projects : ${groups.toString()}');
    } catch (e) {
      final errorMessage = 'Lỗi khi tải danh sách nhóm: $e';
      print(errorMessage);
      emit(ProjectManagerError(message: errorMessage));
    }
  }

  Future<void> createProjectManager(ProjectManager group) async {
    final currentList = state;
    try {
      emit(const ProjectManagerLoading(message: 'Đang tạo nhóm...'));

      // 1 biến tạm để nhận ProjectManager đã có id
      ProjectManager? created;

      await _groupRepository.createProjectManager(
        group,
        onCreated: (newId) {
          created = group.copyWith(id: newId);
        },
      );
      // chắc chắn created không null
      if (created == null) {
        throw Exception('Không lấy được ID nhóm mới');
      }

      // 2. Cập nhật state với đối tượng created (có id)
      if (currentList is ProjectManagerLoaded) {
        final updatedList = [...currentList.projectManager, created!];
        emit(ProjectManagerLoaded(projectManager: updatedList));
      } else {
        emit(ProjectManagerDetailLoaded(projectManager: created!));
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi tạo nhóm: $e';
      print(errorMessage);
      emit(ProjectManagerError(message: errorMessage));
    }
  }

  Future<void> deleteProjectManager(
    ProjectManager projectManager,
    BuildContext context,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Người dùng chưa đăng nhập');

      // Kiểm tra quyền xóa: chỉ owner mới được phép
      if (projectManager.projectOwnerId != user.uid) {
        final msg =
            '🚫 Bạn không có quyền xóa nhóm này vì không phải người tạo.';
        print(msg);
        emit(ProjectManagerError(message: msg));
        return;
      }
      final previousState = state;

      final bool isConfirmed = await DialogUtils.showDeleteConfirmation(
        context: context,
        itemName: projectManager.name,
      );
      if (isConfirmed) {
        emit(const ProjectManagerLoading(message: 'Đang xóa nhóm...'));
        await _groupRepository.deleteProjectManager(projectManager);
        if (previousState is ProjectManagerLoaded) {
          final updatedList =
              previousState.projectManager
                  .where((group) => group.id != projectManager.id)
                  .toList();
          emit(ProjectManagerLoaded(projectManager: updatedList));
        } else if (previousState is ProjectManagerDetailLoaded) {
          emit(ProjectManagerDeleted(projectManagerId: projectManager.id!));
        } else {
          // Trường hợp không xác định, tải lại danh sách
          await readAll();
        }
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi xóa nhóm: $e';
      print(errorMessage);
      emit(ProjectManagerError(message: errorMessage));
    }
  }

  Future<void> readProjectManagerDetail(String groupId) async {
    try {
      emit(ProjectManagerLoading(message: 'Đang tải chi tiết nhóm...'));
      final projectManager = await _groupRepository.getProjectManagerById(
        groupId,
      );
      emit(ProjectManagerDetailLoaded(projectManager: projectManager));
    } catch (e) {
      final errorMessage = 'Lỗi khi tải chi tiết nhóm: $e';
      print(errorMessage);
      emit(ProjectManagerError(message: errorMessage));
    }
  }

  Future<void> updateProjectManager(ProjectManager group) async {
    try {
      emit(const ProjectManagerLoading(message: 'Đang cập nhật nhóm...'));
      await _groupRepository.updateProjectManager(group);
      // Thêm project mới vào danh sách và emit trạng thái mới
      emit(ProjectManagerDetailLoaded(projectManager: group));
    } catch (e) {
      final errorMessage = 'Lỗi khi cập nhật nhóm: $e';
      print(errorMessage);
      emit(ProjectManagerError(message: errorMessage));
    }
  }
}
