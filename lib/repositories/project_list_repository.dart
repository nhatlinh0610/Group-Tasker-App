import '/index.dart';

class ProjectListRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Thêm quan hệ giữa người dùng và dự án
  Future<void> addUserToProject({
    required String projectOwnerId,
    required String projectId,
    required String userId,
  }) async {
    try {
      await _firestore.collection('projectList').add({
        'projectOwnerId': projectOwnerId,
        'projectId': projectId,
        'userId': userId,
        'role': StaffRole.teamMember,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e, st) {
      print('❌ Lỗi thêm user vào project: $e');
      print(st);
      rethrow;
    }
  }

  /// Xóa quan hệ giữa người dùng và dự án
  Future<void> removeUserFromProject({required String relationDocId}) async {
    try {
      await _firestore.collection('projectList').doc(relationDocId).delete();
    } catch (e, st) {
      print('❌ Lỗi xóa relation $relationDocId: $e');
      print(st);
      rethrow;
    }
  }

  /// Lấy danh sách projectId mà user tham gia
  Future<List<String>> getUserProjectIds(String userId) async {
    try {
      final snapshot =
          await _firestore
              .collection('projectList')
              .where('userId', isEqualTo: userId)
              .get();
      return snapshot.docs
          .map((doc) => doc.data()['projectId'] as String)
          .toList();
    } catch (e, st) {
      print('❌ Lỗi lấy projectIds cho user $userId: $e');
      print(st);
      return [];
    }
  }

  /// Lấy danh sách quan hệ theo projectOwnerId và projectId
  Future<List<QueryDocumentSnapshot>> getRelationsByProject({
    required String projectOwnerId,
    required String projectId,
  }) async {
    try {
      final snap =
          await _firestore
              .collection('projectList')
              .where('projectOwnerId', isEqualTo: projectOwnerId)
              .where('projectId', isEqualTo: projectId)
              .get();
      return snap.docs;
    } catch (e, st) {
      print('❌ Lỗi lấy relations cho project $projectId: $e');
      print(st);
      return [];
    }
  }

  /// Lấy toàn bộ document quan hệ của user
  Future<List<QueryDocumentSnapshot>> getRelationsByUser(String userId) async {
    try {
      final snapshot =
          await _firestore
              .collection('projectList')
              .where('userId', isEqualTo: userId)
              .get();
      return snapshot.docs;
    } catch (e, st) {
      print('❌ Lỗi lấy relations cho user $userId: $e');
      print(st);
      return [];
    }
  }
}
