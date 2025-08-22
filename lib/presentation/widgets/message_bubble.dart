import '../../../../index.dart';

class MessageBubble extends StatelessWidget {
  final Messages message;
  final Members members;

  const MessageBubble({super.key, required this.message, required this.members});

  bool get isSentByMe => message.senderId == FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        crossAxisAlignment: isSentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Tên người gửi (chỉ hiển thị khi không phải tin nhắn của mình)
          if (!isSentByMe)
            Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 52),
              child: Text(
                // "${users.name} - ${users.role.displayName}",
                members.displayName!,
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),

          Row(
            mainAxisAlignment: isSentByMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Avatar người gửi (chỉ hiển thị khi không phải tin nhắn của mình)
              if (!isSentByMe) ...[
                CircleAvatar(radius: 20, backgroundImage: NetworkImage(members.avatar!)),
                SizedBox(width: 8),
              ],

              // Khung tin nhắn
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSentByMe ? Color.fromRGBO(190, 160, 230, 1.0) : Colors.white,
                    borderRadius: BorderRadius.circular(20).copyWith(
                      bottomLeft: isSentByMe ? Radius.circular(20) : Radius.circular(0),
                      bottomRight: isSentByMe ? Radius.circular(0) : Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        spreadRadius: 0.5,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Nội dung tin nhắn
                      Text(
                        message.text,
                        style: TextStyle(color: isSentByMe ? Colors.white : Colors.black87, fontSize: 16, height: 1.4),
                        textAlign: TextAlign.left,
                      ),

                      // Thời gian
                      SizedBox(height: 6),
                      Text(
                        _formatTimestamp(message.timestamp),
                        style: TextStyle(color: isSentByMe ? Colors.white70 : Colors.black45, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),

              // Avatar của người gửi (khi là tin nhắn của mình)
              if (isSentByMe) ...[
                SizedBox(width: 8),
                CircleAvatar(radius: 20, backgroundImage: NetworkImage(members.avatar!)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // Hàm định dạng thời gian
  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
