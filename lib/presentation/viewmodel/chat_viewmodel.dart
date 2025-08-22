import '../../../index.dart';

class ChatViewModel {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  late ChatCubit chatCubit;
  bool isLoadingMore = false;
  List<Messages> messages = [];
  List<Members> members = [];

  void init({
    required BuildContext context,
    required String projectId,
    required List<Members> initialMembers,
    required void Function() scrollToBottom,
    required void Function(void Function()) updateState,
  }) {
    members = initialMembers;
    chatCubit = context.read<ChatCubit>();
    chatCubit.loadMessages(projectId);

    scrollController.addListener(() {
      if (scrollController.position.atEdge && scrollController.position.pixels == 0 && !isLoadingMore) {
        loadMoreMessages(projectId, updateState);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollToBottom();
    });
  }

  void dispose() {
    messageController.dispose();
    scrollController.dispose();
  }

  void loadMoreMessages(String projectId, void Function(void Function()) setStateCallback) async {
    setStateCallback(() => isLoadingMore = true);

    try {
      await chatCubit.loadOlderMessages(projectId);
    } finally {
      setStateCallback(() => isLoadingMore = false);
    }
  }

  void sendMessage(String projectId) {
    final text = messageController.text.trim();
    if (text.isNotEmpty) {
      chatCubit.sendText(projectId, text);
      messageController.clear();
    }
  }

  void updateMessagesFromState(ChatState state, void Function() scrollToBottom) {
    if (state is ChatLoaded) {
      messages = state.messages;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollToBottom();
      });
    }
  }

  Members getMemberById(String senderId) {
    return members.firstWhere((m) => m.id == senderId, orElse: () => members.first);
  }
}
