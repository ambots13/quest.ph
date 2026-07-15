import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quest_ph_app/services/chat_service.dart';
import 'package:quest_ph_app/screens/chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _chatService.getConversations(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final chatData = doc.data() as Map<String, dynamic>;
              final List<dynamic> participants = chatData['participants'];
              final String otherUserId = participants.firstWhere((id) => id != _auth.currentUser!.uid);

              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(otherUserId), // Replace with actual user name
                subtitle: Text(chatData['lastMessage'] ?? ''),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(chatId: doc.id, otherUserId: otherUserId),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // For testing, let's create a chat with a predefined user
          // In a real app, you would have a user list to select from
          _chatService.createChat('test_user_b'); // Replace with a valid user ID
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}