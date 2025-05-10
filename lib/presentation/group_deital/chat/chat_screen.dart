import '../../../index.dart';

class ChatScreen extends StatefulWidget {
  final List<Staff> staff;

  const ChatScreen({super.key, required this.staff});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<Staff> staff;
  late List<Message> messages;

  @override
  void initState() {
    super.initState();
    // Thiết lập người dùng hiện tại
    staff = widget.staff;
    // Khởi tạo danh sách tin nhắn
    messages = [];
    // Cuộn xuống tin nhắn mới nhất khi khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleNewMessage(String messageText) {
    setState(() {});

    // Cuộn xuống tin nhắn mới nhất
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    // Giả lập tin nhắn phản hồi sau 1 giây
    Future.delayed(Duration(seconds: 1), () {
      setState(() {});
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(176, 190, 239, 1.0),
              Color.fromRGBO(220, 200, 245, 1.0),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.only(
                            top: 15,
                            left: 15,
                            right: 15,
                            bottom: 10,
                          ),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            final bool showSenderInfo =
                                index == 0 ||
                                messages[index - 1].sender != message.sender;
                            return MessageBubble(
                              message: message,
                              showSenderInfo: showSenderInfo,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              MessageComposer(onSendMessage: _handleNewMessage),
            ],
          ),
        ),
      ),
    );
  }
}
