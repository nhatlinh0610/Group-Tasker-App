import '../../../../index.dart';

class ChatScreen extends StatefulWidget {
  final String projectId;
  final List<Members> members;

  const ChatScreen({super.key, required this.projectId, required this.members});

  @override
  ChatScreenState createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  final ChatViewModel viewModel = ChatViewModel();
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    isDarkMode = ThemeHelper.isDarkMode(context);
    viewModel.init(
      context: context,
      projectId: widget.projectId,
      initialMembers: widget.members,
      scrollToBottom: _scrollToBottom,
      updateState: setState,
    );
  }

  void _scrollToBottom() {
    if (viewModel.scrollController.hasClients) {
      viewModel.scrollController.animateTo(
        viewModel.scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatState>(
      listener: (context, state) {
        if (state is ChatSendSuccess) {
          _scrollToBottom();
        } else if (state is ChatError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is ChatLoaded) {
          viewModel.updateMessagesFromState(state, _scrollToBottom);
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: Container(
            decoration: BoxDecoration(
              gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      child: _buildChatContent(state),
                    ),
                  ),
                  _buildMessageComposer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatContent(ChatState state) {
    if (state is ChatInitial) {
      return const Center(child: Text('Bắt đầu cuộc trò chuyện!', style: TextStyle(fontSize: 16, color: Colors.grey)));
    }

    if (state is ChatLoading && viewModel.messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ChatError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Đã xảy ra lỗi: ${state.message}', style: const TextStyle(fontSize: 16, color: Colors.red)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => viewModel.chatCubit.loadMessages(widget.projectId),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    return _buildMessageList();
  }

  Widget _buildMessageList() {
    final messages = viewModel.messages;

    if (messages.isEmpty) {
      return const Center(child: Text('Không có tin nhắn nào.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    }

    return ListView.builder(
      controller: viewModel.scrollController,
      reverse: true,
      padding: const EdgeInsets.only(top: 15, left: 15, right: 15, bottom: 10),
      itemCount: messages.length + (viewModel.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (viewModel.isLoadingMore && index == 0) {
          return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()));
        }

        final adjustedIndex = viewModel.isLoadingMore ? index - 1 : index;
        final message = messages[adjustedIndex];

        return MessageBubble(members: viewModel.getMemberById(message.senderId), message: message);
      },
    );
  }

  Widget _buildMessageComposer() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: const BoxDecoration(color: Colors.transparent),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: viewModel.messageController,
                style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  hintStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  filled: true,
                  fillColor: isDarkMode ? const Color(0xFF404040) : const Color(0xFFE0E0E0),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
                onSubmitted: (_) => viewModel.sendMessage(widget.projectId),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: isDarkMode ? const Color(0xFF1976D2) : Colors.blue,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: () => viewModel.sendMessage(widget.projectId),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
