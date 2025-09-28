import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import '../models/user.dart';
import '../models/clothing_item.dart';
import '../services/api_service.dart';
import 'add_item_screen.dart';
import 'outfit_picker_screen.dart';

class PublishScreen extends StatefulWidget {

  const PublishScreen( {Key? key, }) : super(key: key);

  @override
  State<PublishScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<PublishScreen> {
  List<ClothingItem> kerchiefs = [];
  List<ClothingItem> shirts = [];
  List<ClothingItem> pants = [];
  bool isLoading = true;
  String? errorMessage;
  
  late User user;
  

  @override
  void initState() {
    super.initState();
  final cachedUserJson = CacheHelper.getUserJson();
     user = User.fromJson(json.decode(cachedUserJson!));

    fetchItems();
  }

  Future<void> fetchItems() async {
    if (user.id == null) {
      setState(() {
        errorMessage = "User ID is null. Cannot load items.";
        isLoading = false;
      });
      return;
    }

    try {
      final k = await ApiService.getItems(user.id!, "kerchief");
      final s = await ApiService.getItems(user.id!, "shirt");
      final p = await ApiService.getItems(user.id!, "pants");

      setState(() {
        kerchiefs = k;
        shirts = s;
        pants = p;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Widget buildCategory(String title, List<ClothingItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: items.isEmpty
              ? const Center(child: Text("No items"))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final imageUrl = "${AppConfig.baseUrl}/items/uploads/${item.filename}";
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[200],
                      ),
                      child: Image.network(imageUrl, fit: BoxFit.cover),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${user.username}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Item',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddItemScreen(user: user, userId: user.id,),
                ),
              ).then((_) => fetchItems()); // refresh after returning
            },
          ),
          IconButton(
            icon: const Icon(Icons.checkroom),
            tooltip: 'Pick Outfit',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OutfitPickerScreen(user: user, userId: user.id,),
                ),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text("Error: $errorMessage"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildCategory("Kerchiefs", kerchiefs),
                      buildCategory("Shirts", shirts),
                      buildCategory("Pants", pants),
                    ],
                  ),
                ),
    );
  }
}
