import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parkit_front/services/owner_service.dart';
import 'package:parkit_front/views/chat/chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  final String currentUserId;

  const ChatListScreen({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),title: const Text("הצ'אטים שלי")),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('chats')
                .where('participants', arrayContains: currentUserId)
                .where('lastUpdated', isGreaterThan: Timestamp(0, 0)) // ✅ added
                .orderBy('lastUpdated', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final chats = snapshot.data?.docs ?? [];

          if (chats.isEmpty) {
            return const Center(child: Text("No chats yet"));
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final data = chat.data() as Map<String, dynamic>;
              final participants = data['participants'] as List<dynamic>? ?? [];

              final otherUserId = participants.firstWhere(
                (id) => id != currentUserId,
                orElse: () => 'unknown or my self',
              );

              return ListTile(
                title: FutureBuilder<String?>(
                  future: OwnerService.fetchOwnerName(otherUserId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text('Chat with...');
                    }
                    if (!snapshot.hasData || snapshot.data == null) {
                      return const Text('Chat with unknown or myself');
                    }
                    return Text('Chat with: ${snapshot.data}');
                  },
                ),

                subtitle: Text(data['lastMessage'] ?? ''),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => ChatScreen(
                            currentUserId: currentUserId,
                            ownerId: otherUserId,
                          ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
