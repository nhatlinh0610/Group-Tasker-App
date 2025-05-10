import '../../../index.dart';

class MessageBubble extends StatefulWidget {
  final Message message;
  final bool showSenderInfo;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.showSenderInfo,
  }) : super(key: key);

  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  @override
  Widget build(BuildContext context) {
    return Container();
    // return Padding(
    //   padding: const EdgeInsets.only(bottom: 8),
    //   child: Column(
    //     crossAxisAlignment:
    //         widget.message.isSentByMe
    //             ? CrossAxisAlignment.end
    //             : CrossAxisAlignment.start,
    //     children: [
    //       if (widget.showSenderInfo && !widget.message.isSentByMe)
    //         Padding(
    //           padding: const EdgeInsets.only(left: 48, bottom: 4),
    //           child: Text(
    //             "${widget.message.sender.name} - ${widget.message.sender.role}",
    //             style: TextStyle(
    //               color: Colors.white,
    //               fontSize: 12,
    //               fontWeight: FontWeight.w500,
    //             ),
    //           ),
    //         ),
    //       Row(
    //         mainAxisAlignment:
    //             widget.message.isSentByMe
    //                 ? MainAxisAlignment.end
    //                 : MainAxisAlignment.start,
    //         crossAxisAlignment: CrossAxisAlignment.end,
    //         children: [
    //           if (!widget.message.isSentByMe) ...[
    //             CircleAvatar(
    //               radius: 16,
    //               backgroundColor: widget.message.sender.avatarColor,
    //               child: Text(
    //                 widget.message.sender.name[0],
    //                 style: TextStyle(
    //                   color: Colors.white,
    //                   fontWeight: FontWeight.bold,
    //                   fontSize: 14,
    //                 ),
    //               ),
    //             ),
    //             SizedBox(width: 8),
    //           ],
    //           Flexible(
    //             child: Container(
    //               constraints: BoxConstraints(
    //                 maxWidth: MediaQuery.of(context).size.width * 0.7,
    //               ),
    //               padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    //               decoration: BoxDecoration(
    //                 color:
    //                     widget.message.isSentByMe
    //                         ? Color.fromRGBO(190, 160, 230, 1.0)
    //                         : Colors.white,
    //                 borderRadius: BorderRadius.circular(20).copyWith(
    //                   bottomLeft:
    //                       widget.message.isSentByMe
    //                           ? Radius.circular(20)
    //                           : Radius.circular(0),
    //                   bottomRight:
    //                       widget.message.isSentByMe
    //                           ? Radius.circular(0)
    //                           : Radius.circular(20),
    //                 ),
    //                 boxShadow: [
    //                   BoxShadow(
    //                     color: Colors.black.withOpacity(0.05),
    //                     offset: Offset(0, 2),
    //                     blurRadius: 4,
    //                   ),
    //                 ],
    //               ),
    //               child: Column(
    //                 crossAxisAlignment: CrossAxisAlignment.end,
    //                 children: [
    //                   Text(
    //                     widget.message.text,
    //                     style: TextStyle(
    //                       color:
    //                           widget.message.isSentByMe
    //                               ? Colors.white
    //                               : Colors.black87,
    //                       fontSize: 16,
    //                     ),
    //                   ),
    //                   SizedBox(height: 4),
    //                   Text(
    //                     widget.message.time,
    //                     style: TextStyle(
    //                       color:
    //                           widget.message.isSentByMe
    //                               ? Colors.white70
    //                               : Colors.black45,
    //                       fontSize: 11,
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ),
    //           if (widget.message.isSentByMe) ...[
    //             SizedBox(width: 8),
    //             CircleAvatar(
    //               radius: 16,
    //               backgroundColor: widget.message.sender.avatarColor,
    //               child: Text(
    //                 widget.message.sender.name[0],
    //                 style: TextStyle(
    //                   color: Colors.white,
    //                   fontWeight: FontWeight.bold,
    //                   fontSize: 14,
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ],
    //       ),
    //     ],
    //   ),
    // );
  }
}
