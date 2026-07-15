
import 'package:flutter/material.dart';
import 'package:quest_ph_app/services/api_service.dart'; // Import ApiService
import 'package:quest_ph_app/models/message.dart'; // Import Message model

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch data from ApiService
    final List<Message> messages = ApiService.getMessages();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          return _MessageListItem(
            message: message,
          );
        },
      ),
    );
  }
}

class _MessageListItem extends StatelessWidget {
  final Message message;

  const _MessageListItem({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      elevation: message.unread ? 4.0 : 1.0, // Highlight unread messages
      child: ListTile(
        leading: CircleAvatar(
          child: Text(message.sender[0]), // Display first letter of sender's name
        ),
        title: Text(
          message.sender,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: message.unread ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        subtitle: Text(
          message.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: message.unread ? Colors.black : Colors.grey,
              ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message.time,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: message.unread ? Theme.of(context).colorScheme.primary : Colors.grey,
                  ),
            ),
            if (message.unread)
              Container(
                margin: const EdgeInsets.only(top: 4.0),
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '1', // Placeholder for unread count
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white),
                ),
              ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => _ChatScreen(senderName: message.sender, initialMessages: [message])), // Pass initial message
          );
        },
      ),
    );
  }
}

class _ChatScreen extends StatefulWidget {
  final String senderName;
  final List<Message> initialMessages;

  const _ChatScreen({required this.senderName, required this.initialMessages});

  @override
  State<_ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<_ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  late List<Message> _messages;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.initialMessages); // Initialize with passed messages
    _scrollToBottom();
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        _messages.add(Message(
          sender: 'You', // Assuming 'You' are the sender
          text: _messageController.text,
          isMe: true,
          time: 'Now', // Placeholder for current time
          unread: false,
        ));
        _messageController.clear();
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with ${widget.senderName}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4.0),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: message.isMe ? Theme.of(context).colorScheme.primary : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.isMe ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton.small(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
