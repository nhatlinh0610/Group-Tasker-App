import '../index.dart';

class ChatRepository with StreamManagerMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User get currentUser {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Bạn cần đăng nhập để thực hiện hành động này');
    }
    return user;
  }

  String get currentUserId => currentUser.uid;

  Stream<List<Messages>> loadMessages(String groupId, {int limit = 50}) {
    const streamKey = StreamManager.chatStream;
    if (isStreamActive(streamKey)) {
      return getStream<List<Messages>>(streamKey)!;
    }

    final controller = getOrCreateController<List<Messages>>(streamKey);
    try {
      // ✅ Thêm validation cho limit
      if (limit <= 0) {
        throw ArgumentError('Limit phải lớn hơn 0');
      }

      final subscription = _firestore
          .collection('group_chats')
          .doc(groupId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .snapshots()
          .listen(
            (QuerySnapshot snapshot) {
              try {
                final messages = <Messages>[];

                for (final doc in snapshot.docs) {
                  if (!doc.exists) {
                    continue;
                  }

                  final data = doc.data();
                  if (data == null) {
                    continue;
                  }

                  try {
                    final messageData = Map<String, dynamic>.from(data as Map<String, dynamic>);
                    messageData['id'] = doc.id;
                    final message = Messages.fromJson(messageData);
                    messages.add(message);
                  } catch (e) {
                    continue;
                  }
                }

                if (!controller.isClosed) {
                  controller.add(messages);
                  cacheData(streamKey, messages);
                } else {}
              } catch (e) {
                if (!controller.isClosed) {
                  controller.addError(NetworkException('Lỗi xử lý tin nhắn: $e'));
                }
              }
            },
            onError: (error) {
              if (!controller.isClosed) {
                controller.addError(NetworkException('Lỗi tải tin nhắn: $error'));
              }
            },
          );
      // ✅ Chỉ add subscription khi khởi tạo thành công
      addSubscription(streamKey, subscription);
    } catch (e) {
      // ✅ Khi có lỗi, đóng controller và không add subscription
      if (!controller.isClosed) {
        controller.addError(NetworkException('Lỗi khởi tạo stream: $e'));
        controller.close();
      }
      disposeStream(streamKey);
    }
    return controller.stream;
  }

  // 2. Gửi tin nhắn văn bản
  Future<Messages> sendTextMessage(String chatId, String text) async {
    try {
      print('🚀 [sendTextMessage] Bắt đầu gửi tin nhắn tới chatId: $chatId, nội dung: "$text"');

      final String messageId = const Uuid().v4();
      final Messages message = Messages(
        id: messageId,
        text: text,
        senderId: currentUserId,
        timestamp: DateTime.now(),
        groupId: chatId,
      );

      await _firestore.runTransaction((transaction) async {
        final messageRef = _firestore.collection('group_chats').doc(chatId).collection('messages').doc(messageId);
        final chatRef = _firestore.collection('group_chats').doc(chatId);
        final chatDoc = await transaction.get(chatRef);
        if (!chatDoc.exists) {
          throw NotFoundException('Chat không tồn tại');
        }

        transaction.set(messageRef, message.toJson());
        transaction.update(chatRef, {
          'lastMessage': text.trim(),
          'lastMessageAt': FieldValue.serverTimestamp(),
          'lastMessageBy': currentUserId,
        });
      });

      // 🔔 Gọi Cloud Function gửi notification
      final functions = FirebaseFunctions.instanceFor(region: 'asia-southeast1');
      final result = await functions.httpsCallable('sendGroupNotification').call({
        'groupId': chatId,
        'title': 'Tin nhắn mới',
        'body': text,
        'excludeCurrentUser': true,
      });

      return message;
    } catch (e, stack) {
      throw Exception('Không thể gửi tin nhắn: ${e.toString()}');
    }
  }

  // 3. Tải tin nhắn cũ hơn (phân trang)
  Future<List<Messages>> loadOlderMessages(String chatId, DateTime oldestMessageTimestamp, {int limit = 50}) async {
    try {
      final querySnapshot =
          await _firestore
              .collection('group_chats')
              .doc(chatId)
              .collection('messages')
              .where('timestamp', isLessThan: oldestMessageTimestamp)
              .orderBy('timestamp', descending: true)
              .limit(limit)
              .get();

      return querySnapshot.docs.map((doc) {
        return Messages.fromJson(doc.data());
      }).toList();
    } catch (e) {
      throw Exception('Không thể tải tin nhắn cũ hơn: ${e.toString()}');
    }
  }

  // // 3. Gửi tin nhắn có file đính kèm
  // Future<Messages> sendFileMessage(
  //   String chatId,
  //   String text,
  //   Map<String, dynamic> sender,
  //   File file,
  //   String fileName,
  // ) async {
  //   final String currentUserId = _auth.currentUser!.uid;
  //   final String messageId = const Uuid().v4();
  //
  //   // Tải file lên Firebase Storage
  //   final String fileExtension = fileName.split('.').last;
  //   final String storagePath = 'chat_files/$chatId/$messageId.$fileExtension';
  //
  //   final TaskSnapshot uploadTask = await _storage
  //       .ref(storagePath)
  //       .putFile(file);
  //   final String fileUrl = await uploadTask.ref.getDownloadURL();
  //
  //   // Xác định loại file dựa vào extension
  //   String fileType = 'other';
  //   if (['jpg', 'jpeg', 'png', 'gif'].contains(fileExtension.toLowerCase())) {
  //     fileType = 'image';
  //   } else if ([
  //     'pdf',
  //     'doc',
  //     'docx',
  //     'xls',
  //     'xlsx',
  //   ].contains(fileExtension.toLowerCase())) {
  //     fileType = 'document';
  //   }
  //
  //   // Tạo tin nhắn có file đính kèm
  //   final Messages message = Messages(
  //     id: messageId,
  //     text: text,
  //     sender: sender,
  //     timestamp: DateTime.now(),
  //     fileUrl: fileUrl,
  //     fileType: fileType,
  //     fileName: fileName,
  //   );
  //
  //   // Lưu tin nhắn vào Firestore
  //   await _firestore
  //       .collection('group_chats')
  //       .doc(chatId)
  //       .collection('messages')
  //       .doc(messageId)
  //       .set(message.toMap());
  //
  //   return message;
  // }

  // 4. Cập nhật tin nhắn
  Future<void> updateMessage(String chatId, String messageId, String newText) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Lấy message document
        final messageRef = _firestore.collection('group_chats').doc(chatId).collection('messages').doc(messageId);

        final messageDoc = await transaction.get(messageRef);

        if (!messageDoc.exists) {
          throw NotFoundException('Tin nhắn không tồn tại');
        }

        final messageData = messageDoc.data()!;
        final messageSenderId = messageData['senderId'] as String?;

        // Kiểm tra quyền sửa tin nhắn
        if (messageSenderId != currentUserId) {
          throw PermissionException('Bạn không có quyền cập nhật tin nhắn này');
        }
        // Cập nhật tin nhắn
        transaction.update(messageRef, {
          'text': newText.trim(),
          'lastEdited': FieldValue.serverTimestamp(),
          'editedBy': currentUserId,
        });
      });
    } catch (e) {
      if (e is NotFoundException || e is PermissionException) rethrow;
      throw NetworkException('Không thể cập nhật tin nhắn: $e');
    }
  }

  // 5. Xóa tin nhắn
  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      final String currentUserId = currentUser.uid;

      await _firestore.runTransaction((transaction) async {
        // Tương tự logic như updateMessage nhưng delete thay vì update
        final messageRef = _firestore.collection('group_chats').doc(chatId).collection('messages').doc(messageId);

        final messageDoc = await transaction.get(messageRef);

        if (!messageDoc.exists) {
          throw NotFoundException('Tin nhắn không tồn tại');
        }

        final messageData = messageDoc.data()!;
        final messageSenderId = messageData['senderId'] as String?;

        // Kiểm tra quyền xóa (logic tương tự updateMessage)
        if (messageSenderId != currentUserId) {
          final chatRef = _firestore.collection('group_chats').doc(chatId);
          final chatDoc = await transaction.get(chatRef);

          if (!chatDoc.exists) {
            throw NotFoundException('Chat không tồn tại');
          }

          final chatData = chatDoc.data()!;
          final projectOwnerId = chatData['projectOwnerId'] as String;
          final projectId = chatData['projectId'] as String;

          bool hasPermission = currentUserId == projectOwnerId;

          if (!hasPermission) {
            final managerRef = _firestore
                .collection('projects')
                .doc(projectId)
                .collection('managers')
                .doc(currentUserId);

            final managerDoc = await transaction.get(managerRef);
            hasPermission = managerDoc.exists;
          }

          if (!hasPermission) {
            throw PermissionException('Bạn không có quyền xóa tin nhắn này');
          }
        }

        // Xóa tin nhắn
        transaction.delete(messageRef);
      });
    } catch (e) {
      if (e is NotFoundException || e is PermissionException) rethrow;
      throw NetworkException('Không thể xóa tin nhắn: $e');
    }
  }
}
