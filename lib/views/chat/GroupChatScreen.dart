import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../const/constants.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String userId;

  const GroupChatScreen({
    Key? key,
    required this.groupId,
    required this.userId,
  }) : super(key: key);

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  List messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool isLoading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    fetchMessages();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => fetchMessages());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchMessages() async {
    final url = "${AppConfig.baseUrl}/users/groups/${widget.groupId}/messages";
    final res = await http.get(Uri.parse(url));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      setState(() {
        messages = data["messages"];
        isLoading = false;
      });

      // scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  Future<void> sendMessage({String? text, String? outfitId}) async {
    if ((text == null || text.isEmpty) && outfitId == null) return;

    final url = "${AppConfig.baseUrl}/users/groups/${widget.groupId}/messages";
    final body = {
      "sender_id": widget.userId,
      "type": outfitId != null ? "outfit" : "text",
      "content": outfitId ?? text,
    };

    await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    _controller.clear();
    fetchMessages();
  }

  Widget buildMessage(Map msg) {
    final isMe = msg["sender_id"] == widget.userId;

    Widget messageContent;

    if (msg["type"] == "text") {
      messageContent = Text(msg["content"]);
    } else if (msg["type"] == "outfit" && msg["content"] != null) {
      messageContent = FutureBuilder<http.Response>(
        future: http.get(Uri.parse("${AppConfig.baseUrl}/outfits/${msg["content"]}")),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const CircularProgressIndicator();
          }
          if (snapshot.hasError || snapshot.data!.statusCode != 200) {
            return const Text("Failed to load outfit");
          }
          final outfit = json.decode(snapshot.data!.body);
          final items = outfit["items"] as List;

          return SizedBox(
            height: 200,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: items.map((i) {
                return Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.network(
                    "${AppConfig.baseUrl}/items/uploads/${i['filename']}",
                    width: 120,
                    fit: BoxFit.cover,
                  ),
                );
              }).toList(),
            ),
          );
        },
      );
    } else {
      messageContent = const SizedBox();
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[100] : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg["sender_username"] ?? "Unknown",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 4),
            messageContent,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Group Chat")),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return buildMessage(messages[index]);
                    },
                  ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => sendMessage(text: _controller.text),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
