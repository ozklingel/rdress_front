import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parkit_front/services/owner_service.dart';

class ChatScreen extends StatefulWidget {
  final String ownerId;
  final String currentUserId;

  const ChatScreen({
    super.key,
    required this.ownerId,
    required this.currentUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  late final String chatId;
  final TextEditingController messageController = TextEditingController();
  String? ownerUsername;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(ownerUsername != null ? 'צ\'אט עם $ownerUsername' : "צ'אט"),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(chatId)
                  .collection('messages')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[docs.length - 1 - index];
                    final isMe = data['sender'] == widget.currentUserId;
                    return ListTile(
                      title: Text(isMe ? 'אתה' : (ownerUsername ?? '')),
                      subtitle: Text(data['text']),
                      tileColor: isMe ? Colors.blue[100] : Colors.grey[300],
                    );
                  },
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
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'הזן הודעה',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void initState() {
    super.initState();
    chatId = widget.currentUserId.compareTo(widget.ownerId) < 0
        ? '${widget.currentUserId}-${widget.ownerId}'
        : '${widget.ownerId}-${widget.currentUserId}';

    _loadOwnerName();
  }

  Future<void> _loadOwnerName() async {
    final name = await OwnerService.fetchOwnerName(widget.ownerId);
    setState(() {
      ownerUsername = name ?? "Owner";
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final chatRef =
        FirebaseFirestore.instance.collection('chats').doc(chatId);

    final messageData = {
      'sender': widget.currentUserId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    };

    // Save the message
    chatRef.collection('messages').add(messageData);

    // Save or update the chat metadata
    chatRef.set({
      'participants': [widget.currentUserId, widget.ownerId],
      'lastMessage': text,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    messageController.clear();
  }
}
