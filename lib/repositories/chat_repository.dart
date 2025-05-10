import '../index.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<void> createGroupChat({
    required String projectId,
    required String projectOwnerId,
  }) async {
    final chatRef =
        _firestore
            .collection('projects')
            .doc(projectId)
            .collection('group_chats')
            .doc(); // tự sinh ID

    await chatRef.set({
      'projectId': projectId,
      'projectOwnerId': projectOwnerId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2) Gửi message vào GroupChat
  Future<void> sendGroupMessage({
    required String projectId,
    required String chatId,
    required String text,
    String? fileUrl,
  }) async {
    final msgRef =
        _firestore
            .collection('projects')
            .doc(projectId)
            .collection('group_chats')
            .doc(chatId)
            .collection('messages')
            .doc(); // tự sinh ID

    await msgRef.set({
      'text': text,
      'senderId': FirebaseAuth.instance.currentUser!.uid,
      'senderName': FirebaseAuth.instance.currentUser!.displayName,
      'timestamp': FieldValue.serverTimestamp(),
      'fileUrl': fileUrl,
    });
  }
}
