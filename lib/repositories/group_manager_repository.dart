import '../index.dart';

class GroupManagerRepository with StreamManagerMixin {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  GroupManagerRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _groupCol {
    return _firestore.collection('groups');
  }

  final functions = FirebaseFunctions.instanceFor(region: 'asia-southeast1');

  User? get currentUser => _auth.currentUser;

  bool _validateAuth() {
    return currentUser != null;
  }

  bool _validateId(String? id) {
    return id != null && id.trim().isNotEmpty;
  }

  Stream<List<GroupManager>> getUserGroupsStream() {
    const streamKey = StreamManager.groupListStream;

    if (isStreamActive(streamKey)) {
      return getStream<List<GroupManager>>(streamKey)!;
    }

    final controller = getOrCreateController<List<GroupManager>>(streamKey);

    if (!_validateAuth()) {
      final errorMsg = '❌ User chưa đăng nhập';
      controller.addError(Exception(errorMsg));
      return controller.stream;
    }

    try {
      final subscription = _groupCol
          .where('memberIds', arrayContains: currentUser!.uid)
          .snapshots()
          .listen(
            (snapshot) {
              final userGroups = snapshot.docs.map((doc) => GroupManager.fromFirestore(doc)).toList();
              if (!controller.isClosed) {
                controller.add(userGroups);
                cacheData(streamKey, userGroups);
              }
            },
            onError: (error, stack) {
              final errMsg = '❌ Lỗi listen groups: $error';
              if (!controller.isClosed) {
                controller.addError(Exception(errMsg));
              }
            },
          );

      addSubscription(streamKey, subscription);
    } catch (e) {
      final errMsg = '❌ Lỗi khi khởi tạo stream: $e';
      controller.addError(Exception(errMsg));
    }

    return controller.stream;
  }

  Future<bool> createGroup(GroupManager group, BuildContext context, {void Function(String newId)? onCreated}) async {
    try {
      if (!_validateAuth()) return false;

      final user = currentUser!;
      final groupId = _groupCol.doc().id;

      final groupData =
          group.copyWith(id: groupId, groupOwnerId: user.uid, createdAt: DateTime.now(), memberIds: [user.uid]).toMap();

      await _groupCol.doc(groupId).set(groupData);

      final memberRef = _groupCol.doc(groupId).collection('members').doc(user.uid);

      final newMember = Members(
        id: groupId,
        groupId: groupId,
        avatar: user.photoURL,
        displayName: user.displayName,
        email: user.email,
        userId: user.uid,
        joinedAt: DateTime.now(),
        role: MemberRole.owner,
        isActive: true,
        addedBy: user.displayName ?? user.email ?? 'Unknown',
        permissions: ['read', 'write', 'delete', 'manage_members'],
      );

      await memberRef.set(newMember.toMap());

      final chatRef = _firestore.collection('group_chats').doc(groupId);
      final groupChat = GroupChat(id: groupId, groupId: groupId, groupOwnerId: user.uid, createdAt: DateTime.now());

      await chatRef.set(groupChat.toJson());

      if (onCreated != null) {
        onCreated(groupId);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateGroupWithModel(GroupManager group) async {
    if (!_validateAuth()) throw Exception('Người dùng chưa đăng nhập');
    if (!_validateId(group.id)) throw Exception('ID group không hợp lệ');

    final docRef = _groupCol.doc(group.id);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      throw Exception('Nhóm không tồn tại');
    }

    await docRef.update(group.toMap(includeId: false));
  }

  Future<bool> deleteGroup(GroupManager group) async {
    try {
      if (!_validateAuth()) return false;
      if (!_validateId(group.id)) return false;

      final user = currentUser!;
      final groupId = group.id!;
      final ownerId = user.uid;

      final groupDocRef = _firestore.collection('users').doc(ownerId).collection('groups').doc(groupId);
      final groupChatRef = _firestore.collection('group_chats').doc(groupId);

      final relationsQuery =
          await _firestore
              .collection('groupList')
              .where('groupId', isEqualTo: groupId)
              .where('groupOwnerId', isEqualTo: user.uid)
              .get();

      final relationDocRefs = relationsQuery.docs.map((doc) => doc.reference).toList();

      await _firestore.runTransaction((transaction) async {
        final relationSnaps = <DocumentSnapshot>[];
        for (final ref in relationDocRefs) {
          final snap = await transaction.get(ref);
          relationSnaps.add(snap);
        }
        transaction.delete(groupDocRef);
        for (final snap in relationSnaps) {
          transaction.delete(snap.reference);
        }
        transaction.delete(groupChatRef);
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<GroupManager> getGroupById({required String groupId}) async {
    try {
      if (!_validateId(groupId)) {
        return GroupManager.empty();
      }

      final result = await functions.httpsCallable('getGroupWithMembers').call({'groupId': groupId.trim()});

      if (result.data == null) {
        return GroupManager.empty();
      }

      final data = Map<String, dynamic>.from(result.data);

      final group = GroupManager.fromMap(data);

      return group;
    } catch (e, stack) {
      return GroupManager.empty();
    }
  }

  Future<List<Map<String, dynamic>>> getUserAssignmentsTasks() async {
    try {
      final functions = FirebaseFunctions.instanceFor(region: 'asia-southeast1');
      final result = await functions.httpsCallable('getUserAssignmentsTasks').call();
      final data = result.data as Map<String, dynamic>;
      print('Kết quả từ getUserAssignmentsTasks: $data');
      final success = data['success'] as bool;
      if (!success) {
        return [];
      }

      final List<Map<String, dynamic>> tasksWithGroup = [];
      final assignments = data['data'] as List<dynamic>;
      print('Số lượng nhiệm vụ được giao: ${assignments.length}');
      for (var assignment in assignments) {
        final taskMap = assignment['task'];
        if (taskMap != null) {
          final taskData = Map<String, dynamic>.from(taskMap as Map);

          tasksWithGroup.add({'task': Task.fromJson(taskData), 'groupId': assignment['groupId']});
        }
      }
      print('Lấy ${tasksWithGroup.length} nhiệm vụ được giao cho người dùng');
      return tasksWithGroup;
    } catch (e, stack) {
      print('Lỗi getUserAssignmentsTasks: $e');
      return [];
    }
  }
}
