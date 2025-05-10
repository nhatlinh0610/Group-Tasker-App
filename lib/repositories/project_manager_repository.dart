import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo/data/models/remote/project_manager.dart';
import 'package:todo/data/models/remote/staff.dart';
import 'package:todo/repositories/project_list_repository.dart';

class ProjectManagerRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ProjectListRepository _projectListRepo;

  ProjectManagerRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ProjectListRepository? projectListRepo,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _projectListRepo = projectListRepo ?? ProjectListRepository();

  CollectionReference<Map<String, dynamic>> get _projectManagerCol {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập');
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('project_manager');
  }

  Future<void> createProjectManager(
    ProjectManager manager, {
    void Function(String newId)? onCreated,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Người dùng chưa đăng nhập');

      final docRef = _projectManagerCol.doc();
      onCreated?.call(docRef.id);

      final me = Staff(
        id: user.uid,
        name: user.displayName ?? 'Unknown',
        email: user.email ?? 'unknown@example.com',
        avatarUrl: user.photoURL,
        role: StaffRole.projectManager,
      );
      final staffList = List<Staff>.from(manager.staffList ?? [])..add(me);
      final managerWithMe = manager.copyWith(staffList: staffList);

      final batch = _firestore.batch();
      batch.set(docRef, managerWithMe.toMap(includeId: false));

      final relationData = {
        'projectOwnerId': user.uid,
        'projectId': docRef.id,
        'userId': user.uid,
        'role': me.role.toString(),
        'createdAt': FieldValue.serverTimestamp(),
      };
      batch.set(_firestore.collection('projectList').doc(), relationData);

      await batch.commit();
    } catch (e, st) {
      print('❌ Lỗi khi tạo ProjectManager: $e');
      print(st);
      rethrow;
    }
  }

  Future<List<ProjectManager>> getMyProjectManagers() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Người dùng chưa đăng nhập');
      print('✅ Người dùng hiện tại: ${user.uid}');

      // Lấy tất cả dự án mà người dùng tham gia
      print('📌 Đang truy vấn projectList...');
      final relSnap =
          await _firestore
              .collection('projectList')
              .where('userId', isEqualTo: user.uid)
              .get();
      print('✅ Số lượng dự án tìm thấy: ${relSnap.docs.length}');

      final projectRefs =
          relSnap.docs.map((d) {
            final data = d.data();
            return {
              'projectId': data['projectId'] as String,
              'projectOwnerId': data['projectOwnerId'] as String,
            };
          }).toList();
      print('📌 Danh sách projectRefs: $projectRefs');

      if (projectRefs.isEmpty) {
        print('⚠️ Không có dự án nào.');
        return [];
      }

      // Đọc từng dự án theo projectId và projectOwnerId
      final futures =
          projectRefs.map((ref) async {
            try {
              print(
                '📌 Đang lấy ProjectManager: ${ref['projectId']} từ owner: ${ref['projectOwnerId']}',
              );
              final projId = ref['projectId']!;
              final ownerId = ref['projectOwnerId']!;
              final docRef = _firestore
                  .collection('users')
                  .doc(ownerId)
                  .collection('project_manager')
                  .doc(projId);

              final doc = await docRef.get();

              if (doc.exists && doc.data() != null) {
                final data = doc.data()!..['id'] = doc.id;
                print('✅ Tìm thấy ProjectManager: ${data['id']}');
                return ProjectManager.fromMap(data);
              } else {
                print('⚠️ Không tìm thấy ProjectManager: ${ref['projectId']}');
                return null;
              }
            } catch (e) {
              if (e.toString().contains('permission-denied')) {
                print(
                  '🚫 Không có quyền truy cập projectId: ${ref['projectId']}',
                );
                return null;
              }
              print('❌ Lỗi khi đọc ProjectManager: ${ref['projectId']} - $e');
              rethrow;
            }
          }).toList();

      final results = await Future.wait(futures);
      print(
        '✅ Tổng số ProjectManager hợp lệ: ${results.where((pm) => pm != null).length}',
      );
      return results.where((pm) => pm != null).cast<ProjectManager>().toList();
    } catch (e, st) {
      print('❌ Lỗi khi lấy ProjectManagers: $e');
      print('🧵 StackTrace:\n$st');
      return [];
    }
  }

  Future<ProjectManager> getProjectManagerById(String projectId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Người dùng chưa đăng nhập');

      // Truy vấn bảng projectList để tìm ownerId của projectId
      final querySnap =
          await _firestore
              .collection('projectList')
              .where('userId', isEqualTo: user.uid)
              .where('projectId', isEqualTo: projectId)
              .limit(1)
              .get();

      if (querySnap.docs.isEmpty) {
        throw Exception('Không tìm thấy quan hệ với dự án có ID: $projectId');
      }

      final ownerId = querySnap.docs.first.data()['projectOwnerId'] as String;

      // Lấy ProjectManager từ đúng owner
      final doc =
          await _firestore
              .collection('users')
              .doc(ownerId)
              .collection('project_manager')
              .doc(projectId)
              .get();

      if (!doc.exists || doc.data() == null) {
        throw Exception('Không tìm thấy dự án với ID: $projectId');
      }

      final data = doc.data()!..['id'] = doc.id;
      return ProjectManager.fromMap(data);
    } catch (e, st) {
      print('❌ Lỗi khi lấy chi tiết dự án: $e');
      print('🧵 StackTrace:\n$st');
      rethrow;
    }
  }

  Future<void> updateProjectManager(ProjectManager manager) async {
    if (manager.id == null) throw Exception('ID dự án không được null');
    try {
      await _projectManagerCol
          .doc(manager.id)
          .update(manager.toMap(includeId: false));
    } catch (e, st) {
      print('❌ Lỗi cập nhật dự án: $e');
      print(st);
      rethrow;
    }
  }

  Future<void> deleteProjectManager(ProjectManager project) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập');
    if (project.id == null) throw Exception('ID dự án không được null');

    try {
      await _projectManagerCol.doc(project.id).delete();
      final relations = await _projectListRepo.getRelationsByProject(
        projectOwnerId: user.uid,
        projectId: project.id!,
      );
      for (final doc in relations) {
        await _projectListRepo.removeUserFromProject(relationDocId: doc.id);
      }
    } catch (e, st) {
      print('❌ Lỗi xóa dự án: $e');
      print(st);
      rethrow;
    }
  }
}
