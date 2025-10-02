import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/views/chat/GroupChatScreen.dart';
import '../../const/constants.dart';
import '../../services/api_service.dart';

class MyOutfitsScreen extends StatefulWidget {
  final String? userId;
  const MyOutfitsScreen({required this.userId, Key? key}) : super(key: key);

  @override
  State<MyOutfitsScreen> createState() => _MyOutfitsScreenState();
}

class _MyOutfitsScreenState extends State<MyOutfitsScreen> {
  bool isLoading = true;
  String? errorMessage;
  List outfits = [];

  @override
  void initState() {
    super.initState();
    fetchOutfits();
  }

  Future<void> fetchOutfits() async {
    if (widget.userId == null) {
      setState(() {
        errorMessage = "User ID is null";
        isLoading = false;
      });
      return;
    }

    try {
      final url = "${AppConfig.baseUrl}/outfits/${widget.userId}";
      final res = await ApiService.getRequest(url);
      final data = json.decode(res);

      if (data["success"]) {
        setState(() {
          outfits = data["outfits"];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data["error"] ?? "Failed to load outfits";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> shareOutfitToGroup(String outfitId) async {
    try {
      // 1. Fetch groups of the user
      final url = "${AppConfig.baseUrl}/users/groups?user_id=${widget.userId}";
      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) throw Exception("Failed to load groups");

      final groups = json.decode(res.body) as List;

      // 2. Show dialog to pick group
      final selectedGroup = await showDialog<Map?>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Share to Group"),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final g = groups[index];
                  return ListTile(
                    title: Text(g["name"]),
                    onTap: () => Navigator.pop(context, g),
                  );
                },
              ),
            ),
          );
        },
      );

      if (selectedGroup == null) return;

      // 3. Send outfit to selected group chat
      final sendUrl =
          "${AppConfig.baseUrl}/users/groups/${selectedGroup["id"]}/messages";
      final body = {
        "sender_id": widget.userId,
        "type": "outfit",
        "content": outfitId,
      };

      final sendRes = await http.post(
        Uri.parse(sendUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      if (sendRes.statusCode == 200) {
        // Navigate to chat
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupChatScreen(
              groupId: selectedGroup["id"],
              userId: widget.userId!,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to share outfit")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget buildOutfit(Map outfit) {
    final items = outfit["items"] as List;
    final outfitId = outfit["outfit_id"]; // assuming backend returns this

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Outfit: ${outfit['created_at'].substring(0, 10)}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (items.isNotEmpty)
              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: items.map((i) {
                    return Container(
                      width: 150,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        children: [
                          Expanded(
                            child: Image.network(
                              "${AppConfig.baseUrl}/items/uploads/${i['filename']}",
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            i["category"].toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              )
            else
              const Text("No items in this outfit"),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text("Share to Group"),
              onPressed: () => shareOutfitToGroup(outfitId),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Outfits")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text("Error: $errorMessage"))
              : outfits.isEmpty
                  ? const Center(child: Text("No outfits found"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: outfits.length,
                      itemBuilder: (context, index) =>
                          buildOutfit(outfits[index]),
                    ),
    );
  }
}
