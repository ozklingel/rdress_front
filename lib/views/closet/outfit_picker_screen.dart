import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart' as cs;
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/models/user.dart';
import 'package:parkit_front/services/api_service.dart';
import '../../models/clothing_item.dart';

class OutfitPickerScreen extends StatefulWidget {
  final String? userId;
  const OutfitPickerScreen({required this.userId, required User user});

  @override
  State<OutfitPickerScreen> createState() => _OutfitPickerScreenState();
}

class _OutfitPickerScreenState extends State<OutfitPickerScreen> {
  Map<String, List<ClothingItem>> items = {};
  Map<String, ClothingItem?> selected = {};

  final List<String> categories = [
    'hat',
    'kerchief',
    'shirt',
    'jacket',
    'dress',
    'pants',
    'shoes',
    'bag',
    'accessories',
  ];

  @override
  void initState() {
    super.initState();
    for (var cat in categories) {
      selected[cat] = null;
    }
    loadItems();
  }

  void loadItems() async {
    for (var category in categories) {
      final data = await ApiService.getItems(widget.userId, category);
      setState(() => items[category] = data);
    }
  }

  Future<void> saveOutfit() async {
    final chosen = selected.entries
        .where((e) => e.value != null)
        .map((e) => {"category": e.key, "item_id": e.value!.id})
        .toList();

    if (chosen.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one item.")),
      );
      return;
    }

    final url = Uri.parse("${AppConfig.baseUrl}/outfits/save");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": widget.userId,
        "items": chosen,
      }),
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Outfit saved successfully!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save outfit: ${res.body}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick Outfit')),
      body: SingleChildScrollView(
        child: Column(
          children: categories.map((cat) {
            final list = items[cat] ?? [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    cat.toUpperCase(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (list.isNotEmpty)
                  cs.CarouselSlider(
                    items: list
                        .map((i) => GestureDetector(
                              onTap: () => setState(() => selected[cat] = i),
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected[cat]?.id == i.id
                                        ? Colors.blue
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: Image.network(
                                  '${AppConfig.baseUrl}/items/uploads/${i.filename}',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ))
                        .toList(),
                    options: cs.CarouselOptions(
                      height: 200,
                      enlargeCenterPage: true,
                      enableInfiniteScroll: false,
                    ),
                  )
                else
                  const Text('No items'),
                const SizedBox(height: 20),
              ],
            );
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: saveOutfit,
        icon: const Icon(Icons.save),
        label: const Text("Save Outfit"),
      ),
    );
  }
}
