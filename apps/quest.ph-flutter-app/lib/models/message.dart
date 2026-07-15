class Message {
  final String sender;
  final String text;
  final bool isMe;
  final String time;
  final bool unread;

  Message({
    required this.sender,
    required this.text,
    required this.isMe,
    required this.time,
    required this.unread,
  });
}