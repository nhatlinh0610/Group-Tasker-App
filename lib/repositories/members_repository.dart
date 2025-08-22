import '../index.dart';

class StaffRepository with StreamManagerMixin {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StaffRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<bool> sendJoinRequest({required String groupId, required String role, required DateTime expiresAt}) async {
    try {
      if (groupId.isEmpty || role.isEmpty) {
        return false;
      }

      final user = currentUser;
      if (user == null) {
        return false;
      }

      final docRef = _firestore.collection('join_requests').doc();
      final now = DateTime.now();

      await _firestore.runTransaction((transaction) async {
        final groupRef = _firestore.collection('groups').doc(groupId);
        final groupSnap = await transaction.get(groupRef);

        if (!groupSnap.exists) {
          throw Exception('Group không tồn tại');
        }

        final groupData = groupSnap.data()!;
        final memberIds = List<String>.from(groupData['memberIds'] ?? []);

        if (memberIds.contains(user.uid)) {
          throw Exception('User đã là thành viên');
        }

        final existingQuery =
            await _firestore
                .collection('join_requests')
                .where('groupId', isEqualTo: groupId)
                .where('requestedBy', isEqualTo: user.uid)
                .where('status', isEqualTo: 'pending')
                .get();

        if (existingQuery.docs.isNotEmpty) {
          throw Exception('Đã có request pending');
        }
        transaction.set(docRef, {
          'id': docRef.id,
          'groupId': groupId,
          'groupOwnerId': groupData['groupOwnerId'],
          'requestedBy': user.uid,
          'createdAt': Timestamp.fromDate(now),
        });
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Stream<List<JoinRequest>> fetchRequestsWithUserData({required String groupOwnerId, required String groupId}) {
    final user = currentUser;
    print('🔍 [fetchRequestsWithUserData] groupId: $groupId, groupOwnerId: $groupOwnerId, currentUser: ${user?.uid}');
    if (user == null || user.uid != groupOwnerId) {
      return const Stream.empty();
    }

    final streamKey = StreamManager.invitationsStream;
    if (isStreamActive(streamKey)) {
      return getStream<List<JoinRequest>>(streamKey)!;
    }

    final controller = getOrCreateController<List<JoinRequest>>(streamKey);
    print('🔧 [fetchRequestsWithUserData] Tạo mới stream join_requests cho groupId: $groupId');

    try {
      final subscription = _firestore
          .collection('join_requests')
          .where('groupId', isEqualTo: groupId)
          .snapshots()
          .listen(
            (snapshot) async {
              final joinRequests = <JoinRequest>[];

              if (snapshot.metadata.isFromCache) {
                print('📱 [fetchRequestsWithUserData] Data từ cache - không tính read');
              } else {
                print('🌐 [fetchRequestsWithUserData] Data từ server - ${snapshot.docs.length} documents');
              }

              for (final doc in snapshot.docs) {
                try {
                  final data = {'id': doc.id, ...doc.data()};
                  print('📥 [fetchRequestsWithUserData] Document join_request loaded: $data');

                  final joinRequestItem = JoinRequest.fromJson(data);

                  // 🔥 Load thêm user info
                  final userDoc = await _firestore.collection('users').doc(joinRequestItem.requestedBy).get();
                  if (userDoc.exists) {
                    final userData = {'id': userDoc.id, ...userDoc.data()!};
                    final userModel = Users.fromJson(userData);

                    print(
                      '👤 [fetchRequestsWithUserData] Loaded userInfo for ${userModel.id}: ${userModel.displayName}',
                    );
                    joinRequests.add(joinRequestItem.copyWith(userInfo: userModel));
                  } else {
                    print('⚠️ [fetchRequestsWithUserData] Không tìm thấy user ${joinRequestItem.requestedBy}');
                    joinRequests.add(joinRequestItem);
                  }
                } catch (e) {
                  print('❌ [fetchRequestsWithUserData] Error parsing JoinRequest from doc ${doc.id}: $e');
                }
              }

              if (!controller.isClosed) {
                print('✅ [fetchRequestsWithUserData] Emit joinRequests list với ${joinRequests.length} item(s)');
                controller.add(joinRequests);
                cacheData(streamKey, joinRequests);
              }
            },
            onError: (error) {
              print('❌ [fetchRequestsWithUserData] Lỗi listen join_requests: $error');
              if (!controller.isClosed) {
                controller.addError(Exception('Lỗi khi tải lời mời: $error'));
              }
            },
          );

      addSubscription(streamKey, subscription);
    } catch (e) {
      controller.addError(Exception('Lỗi khi khởi tạo stream lời mời: $e'));
    }

    return controller.stream;
  }

  Future<bool> updateRequestStatus({required String reqId, required bool approve}) async {
    try {
      final user = currentUser;
      if (user == null) {
        print('❌ Người dùng chưa đăng nhập');
        return false;
      }

      await _firestore.runTransaction((transaction) async {
        final reqRef = _firestore.collection('join_requests').doc(reqId);
        final reqSnap = await transaction.get(reqRef);
        if (!reqSnap.exists) {
          print('❌ Không tìm thấy join_request');
          throw Exception('Request không tồn tại');
        }

        final data = reqSnap.data()!;
        final groupId = data['groupId'] as String;
        final userId = data['requestedBy'] as String;

        // 🔥 Đọc group trước khi update
        final groupRef = _firestore.collection('groups').doc(groupId);
        final groupSnap = await transaction.get(groupRef);
        if (!groupSnap.exists) {
          print('❌ Không tìm thấy group');
          throw Exception('Group không tồn tại');
        }

        final groupData = groupSnap.data()!;
        final memberIds = List<String>.from(groupData['memberIds'] ?? []);
        final groupOwnerId = groupData['groupOwnerId'] as String?;

        // 🔎 Log check owner
        print('🔍 currentUser.uid: ${user.uid}');
        print('🔍 groupOwnerId trong groupSnap: $groupOwnerId');

        final newStatus = approve ? 'approved' : 'rejected';

        // ✅ Bắt đầu write sau khi đọc xong
        transaction.update(reqRef, {
          'status': newStatus,
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedBy': user.uid,
        });

        if (approve) {
          if (memberIds.contains(userId)) {
            print('⚠️ User đã là member, không thêm lại');
          } else {
            transaction.update(groupRef, {
              'memberIds': FieldValue.arrayUnion([userId]),
            });
            print('✅ Đã thêm user vào memberIds của group');
          }
        }

        transaction.delete(reqRef);
        print('✅ Đã duyệt và xóa join_request');
      });

      return true;
    } catch (e) {
      print('❌ Lỗi trong updateRequestStatus (transaction): $e');
      return false;
    }
  }
}
