import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo/data/models/remote/join_request.dart';

class StaffRepository {
  final FirebaseFirestore _fs;
  final FirebaseAuth _auth;

  StaffRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _fs = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  /// Gửi yêu cầu tham gia dự án
  Future<void> sendJoinRequest({
    required String projectOwnerId,
    required String projectId,
    required String role,
    required DateTime expiresAt,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    try {
      final docRef = _fs.collection('join_requests').doc();
      final now = DateTime.now();
      final nonce = Random().nextInt(1 << 32).toString();

      await docRef.set({
        'projectOwnerId': projectOwnerId,
        'projectId': projectId,
        'requestedBy': user.uid,
        'requestedName': user.displayName ?? '',
        'requestedAvatar': user.photoURL,
        'requestedEmail': user.email ?? '',
        'role': role,
        'issuedAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(expiresAt),
        'nonce': nonce,
        'status': 'pending',
        'createdAt': Timestamp.fromDate(now),
      });
    } catch (e, st) {
      print('❌ Lỗi khi gửi join request: $e');
      print(st);
      rethrow;
    }
  }

  /// Stream các yêu cầu kèm thông tin user
  Stream<List<JoinRequest>> fetchRequestsWithUserData({
    required String projectOwnerId,
    required String projectId,
  }) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    if (uid != projectOwnerId) {
      print('⚠️ Không có quyền xem yêu cầu tham gia dự án này');
      return const Stream.empty();
    }
    return _fs
        .collection('join_requests')
        .where('projectOwnerId', isEqualTo: projectOwnerId)
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) {
                final data = {'id': d.id, ...d.data()};
                return JoinRequest.fromJson(data);
              }).toList(),
        );
  }

  /// Duyệt (approve/reject) và xóa request
  Future<void> updateRequestStatus({
    required String reqId,
    required bool approve,
  }) async {
    print(
      '➡️ Bắt đầu hàm updateRequestStatus với reqId: $reqId, approve: $approve',
    );
    final uid = _auth.currentUser?.uid;
    print('➡️ UID người dùng hiện tại: $uid');
    if (uid == null) throw Exception('Chưa đăng nhập');

    // Lấy thông tin request
    print('➡️ Đang lấy thông tin request từ Firestore...');
    final reqRef = _fs.collection('join_requests').doc(reqId);
    final doc = await reqRef.get();
    print('➡️ Đã lấy document, tồn tại: ${doc.exists}');
    if (!doc.exists) throw Exception('Yêu cầu không tồn tại');

    final data = doc.data()!;
    final projectOwnerId = data['projectOwnerId'] as String;
    final projectId = data['projectId'] as String;
    print(
      '➡️ Thông tin request - projectOwnerId: $projectOwnerId, projectId: $projectId',
    );

    // Kiểm tra quyền - cần kiểm tra chủ dự án HOẶC PM/TL
    bool isOwner = (uid == projectOwnerId);
    bool canManage = false;
    print('➡️ Kiểm tra quyền - isOwner: $isOwner');

    if (!isOwner) {
      print('➡️ Không phải chủ dự án, kiểm tra quyền PM/TL...');
      final projectDoc =
          await _fs
              .collection('users')
              .doc(projectOwnerId)
              .collection('project_manager')
              .doc(projectId)
              .get();

      print('➡️ Đã lấy thông tin dự án, tồn tại: ${projectDoc.exists}');
      if (projectDoc.exists) {
        final projectData = projectDoc.data()!;
        final staffList = projectData['staffList'] as List<dynamic>?;
        print('➡️ staffList có dữ liệu: ${staffList != null}');

        if (staffList != null) {
          print('➡️ Đang tìm người dùng $uid trong staffList...');
          final currentUserStaff = staffList.firstWhere(
            (staff) => staff['id'] == uid,
            orElse: () => null,
          );

          print(
            '➡️ Kết quả tìm kiếm trong staffList: ${currentUserStaff != null ? 'Tìm thấy' : 'Không tìm thấy'}',
          );
          if (currentUserStaff != null) {
            final role = currentUserStaff['role'] as String?;
            canManage = (role == 'projectManager' || role == 'teamLead');
            print('➡️ Role: $role, canManage: $canManage');
          }
        }
      }

      if (!canManage) {
        print(
          '❌ Không có quyền duyệt yêu cầu - Không phải owner và không phải PM/TL',
        );
        throw Exception('Không có quyền duyệt yêu cầu');
      }
    }

    final newStatus = approve ? 'approved' : 'rejected';
    print('➡️ Cập nhật trạng thái thành: $newStatus');

    try {
      print('➡️ Đang cập nhật trạng thái request...');
      await reqRef.update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': uid,
      });
      print('✅ Đã cập nhật trạng thái request thành công');

      if (approve) {
        print('➡️ Request được chấp nhận, thực hiện các bước tiếp theo...');
        final updatedDoc = await reqRef.get();
        final requestData = updatedDoc.data()!;
        print('➡️ Đã lấy lại thông tin request sau khi cập nhật');

        final projectOwnerId = requestData['projectOwnerId'] as String;
        final projId = requestData['projectId'] as String;
        final userId = requestData['requestedBy'] as String;
        final requestedRole = requestData['role'] as String;
        print(
          '➡️ Thông tin chi tiết - owner: $projectOwnerId, projId: $projId, userId: $userId, role: $requestedRole',
        );

        final userName =
            requestData['requestedName'] as String? ?? 'Không có tên';
        final userEmail = requestData['requestedEmail'] as String? ?? '';
        final userAvatar = requestData['requestedAvatar'] as String?;
        print('➡️ Thông tin người dùng - name: $userName, email: $userEmail');

        print('➡️ Đang cập nhật staffList trong project_manager...');
        final pmRef = _fs
            .collection('users')
            .doc(projectOwnerId)
            .collection('project_manager')
            .doc(projId);

        print('➡️ Bắt đầu transaction để cập nhật staffList...');
        await _fs.runTransaction((tx) async {
          print('➡️ Đang lấy document trong transaction...');
          final snap = await tx.get(pmRef);
          print('➡️ Document tồn tại: ${snap.exists}');
          if (!snap.exists) {
            print('❌ Dự án không tồn tại trong transaction');
            throw Exception('Dự án không tồn tại');
          }

          final projectData = snap.data()!;
          print('➡️ Đã lấy dữ liệu dự án trong transaction');
          List<dynamic> staffList = List<dynamic>.from(
            projectData['staffList'] ?? [],
          );
          print('➡️ staffList hiện tại có ${staffList.length} thành viên');

          final newStaff = {
            'id': userId,
            'name': userName,
            'role': requestedRole,
            'email': userEmail,
            'avatarUrl': userAvatar,
          };
          print('➡️ Đã tạo đối tượng staff mới');

          print(
            '➡️ Kiểm tra người dùng $userId đã tồn tại trong staffList chưa...',
          );
          final existingIndex = staffList.indexWhere(
            (staff) => staff['id'] == userId,
          );
          print('➡️ existingIndex: $existingIndex');

          if (existingIndex >= 0) {
            print('➡️ Người dùng đã tồn tại, cập nhật thông tin');
            staffList[existingIndex] = newStaff;
          } else {
            print('➡️ Thêm người dùng mới vào staffList');
            staffList.add(newStaff);
          }

          // Cập nhật staffIds từ staffList
          final staffIds =
              staffList.map((staff) => staff['id'] as String).toList();
          print('➡️ Đã tạo staffIds: $staffIds');

          print('➡️ Đang cập nhật document trong transaction...');
          tx.update(pmRef, {
            'staffList': staffList,
            'staffIds': staffIds,
            'lastUpdated': FieldValue.serverTimestamp(),
            'lastUpdatedBy': uid,
          });
          print('➡️ Đã cập nhật document trong transaction');
        });
        print('✅ Transaction thành công');

        print('➡️ Đang thêm vào collection projectList...');
        try {
          await _fs.collection('projectList').add({
            'projectOwnerId': projectOwnerId,
            'projectId': projId,
            'userId': userId,
            'role': requestedRole,
            'joinedAt': FieldValue.serverTimestamp(),
            'approvedBy': uid,
          });
          print('✅ Đã thêm vào projectList thành công');
        } catch (e) {
          print('❌ Lỗi khi thêm vào projectList: $e');
          throw e;
        }

        print('➡️ Quá trình chấp nhận đã hoàn tất');
      }

      print('➡️ Đang xóa request...');
      await reqRef.delete();
      print('✅ Đã xóa request thành công');

      print('✅ Hoàn tất toàn bộ quy trình updateRequestStatus');
    } catch (e, st) {
      print('❌ Lỗi khi cập nhật trạng thái yêu cầu: $e');
      print('❌ Stack trace: $st');
      rethrow;
    }
  }
}
