import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/views/closet/MyOutfitsScreen.dart';
import '../../models/user.dart';
import '../../models/clothing_item.dart';
import '../../services/api_service.dart';
import 'add_item_screen.dart';
import 'outfit_picker_screen.dart';

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({Key? key}) : super(key: key);

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  late User user;

  final categories = [
  {"title": "Shirts", "icon": Icons.checkroom, "key": "shirt"},
  {"title": "Pants", "icon": Icons.shopping_bag, "key": "pants"},
  {"title": "Dresses", "icon": Icons.dry_cleaning, "key": "dress"},
  {"title": "Shoes", "icon": Icons.directions_walk, "key": "shoes"},
  {"title": "Jackets", "icon": Icons.emoji_people, "key": "jacket"},
  {"title": "Hats", "icon": Icons.umbrella, "key": "hat"},
  {"title": "Kerchiefs", "icon": Icons.face, "key": "kerchief"},
  {"title": "Bags", "icon": Icons.work, "key": "bag"},
  {"title": "Accessories", "icon": Icons.watch, "key": "accessories"},
];


  @override
  void initState() {
    super.initState();
    final cachedUserJson = CacheHelper.getUserJson();
    user = User.fromJson(json.decode(cachedUserJson!));
  }

  Widget buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryItemsScreen(
                  user: user,
                  categoryKey: category["key"] as String,
                  categoryTitle: category["title"] as String,
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.blue[100],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category["icon"] as IconData, size: 48, color: Colors.blue[800]),
                const SizedBox(height: 10),
                Text(
                  category["title"] as String,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${user.username}"),
        actions: [
          IconButton(
  icon: const Icon(Icons.view_list),
  tooltip: 'My Outfits',
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MyOutfitsScreen(userId: user.id),
      ),
    );
  },
),

          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Item',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddItemScreen(user: user, userId: user.id),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.checkroom),
            tooltip: 'Pick Outfit',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OutfitPickerScreen(user: user, userId: user.id),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: buildCategoryGrid(),
      ),
    );
  }
}

class CategoryItemsScreen extends StatefulWidget {
  final User user;
  final String categoryKey;
  final String categoryTitle;

  const CategoryItemsScreen({
    Key? key,
    required this.user,
    required this.categoryKey,
    required this.categoryTitle,
  }) : super(key: key);

  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  List<ClothingItem> items = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchCategoryItems();
  }

  Future<void> fetchCategoryItems() async {
    try {
      final fetchedItems = await ApiService.getItems(widget.user.id!, widget.categoryKey);
      setState(() {
        items = fetchedItems;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryTitle)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text("Error: $errorMessage"))
              : items.isEmpty
                  ? const Center(child: Text("No items in this category"))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final imageUrl = "${AppConfig.baseUrl}/items/uploads/${item.filename}";
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey[200],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(imageUrl, fit: BoxFit.cover),
                          ),
                        );
                      },
                    ),
    );
  }
}
