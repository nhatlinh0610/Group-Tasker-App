import '../../index.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepo;
  StreamSubscription<List<Messages>>? _messagesSubscription;

  // Bộ lưu trữ tin nhắn để hỗ trợ phân trang
  List<Messages> _loadedMessages = [];
  DateTime? _oldestMessageTimestamp;

  ChatCubit({required ChatRepository chatRepo}) : _chatRepo = chatRepo, super(ChatInitial());

  // Tải tin nhắn ban đầu
  void loadMessages(String projectId, {int limit = 50}) {
    emit(ChatLoading(message: "Đang tải tin nhắn..."));
    _messagesSubscription?.cancel();

    try {
      _messagesSubscription = _chatRepo
          .loadMessages(projectId, limit: limit)
          .listen(
            (messages) {
              _loadedMessages = messages;

              if (messages.isNotEmpty) {
                _oldestMessageTimestamp = messages.last.timestamp;
              }

              emit(ChatLoaded(messages));
            },
            onError: (error) {
              emit(ChatError(error.toString()));
            },
          );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // Tải tin nhắn cũ hơn (phân trang)
  Future<void> loadOlderMessages(String chatId) async {
    if (_oldestMessageTimestamp == null) return;

    try {
      // Tải tin nhắn cũ hơn
      final olderMessages = await _chatRepo.loadOlderMessages(chatId, _oldestMessageTimestamp!);

      // Nếu có tin nhắn cũ hơn
      if (olderMessages.isNotEmpty) {
        // Cập nhật timestamp tin nhắn cũ nhất
        _oldestMessageTimestamp = olderMessages.last.timestamp;

        // Thêm tin nhắn cũ vào danh sách
        _loadedMessages.addAll(olderMessages);

        // Phát state mới với danh sách tin nhắn được cập nhật
        emit(ChatLoaded(_loadedMessages));
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Gửi tin nhắn văn bản
  Future<void> sendText(String chatId, String text) async {
    emit(ChatSending());
    try {
      final msg = await _chatRepo.sendTextMessage(chatId, text);
      if (msg.text.isEmpty) {
        emit(ChatError('Tin nhắn không được để trống'));
        return;
      } else if (msg.text.length > 1000) {
        emit(ChatError('Tin nhắn quá dài, tối đa 1000 ký tự'));
        return;
      }
      print('✅ [sendText] Gửi tin nhắn thành công: $msg');
      await SoundService.playSendSound();
      emit(ChatSendSuccess(msg)); // Chỉ emit ChatSendSuccess
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // Xóa tin nhắn
  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      await _chatRepo.deleteMessage(chatId, messageId);

      // Loại bỏ tin nhắn khỏi danh sách
      _loadedMessages.removeWhere((msg) => msg.id == messageId);

      // Phát state mới
      emit(ChatLoaded(_loadedMessages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // Cập nhật tin nhắn
  Future<void> updateMessage(String chatId, String messageId, String newText) async {
    try {
      await _chatRepo.updateMessage(chatId, messageId, newText);

      // Tìm và cập nhật tin nhắn trong danh sách
      final index = _loadedMessages.indexWhere((msg) => msg.id == messageId);
      if (index != -1) {
        final updatedMessage = _loadedMessages[index].copyWith(
          text: newText,
          lastEdited: DateTime.now(),
        );
        _loadedMessages[index] = updatedMessage;

        // Phát state mới
        emit(ChatLoaded(_loadedMessages));
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}

// Lưu ý: Bạn cần thêm các phương thức hỗ trợ trong lớp Messages
