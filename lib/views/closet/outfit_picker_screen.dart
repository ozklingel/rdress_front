import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart' as cs;
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/models/user.dart';
import '../../models/clothing_item.dart';
import '../../services/api_service.dart';

class OutfitPickerScreen extends StatefulWidget {
  final String? userId;
  OutfitPickerScreen({required this.userId, required User user});

  @override
  State<OutfitPickerScreen> createState() => _OutfitPickerScreenState();
}

class _OutfitPickerScreenState extends State<OutfitPickerScreen> {
  Map<String, List<ClothingItem>> items = {};
  Map<String, ClothingItem?> selected = {'kerchief': null, 'shirt': null, 'pants': null};

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  void loadItems() async {
    for (var category in ['kerchief', 'shirt', 'pants']) {
      final data = await ApiService.getItems(widget.userId, category);
      setState(() => items[category] = data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pick Outfit')),
      body: SingleChildScrollView(
        child: Column(
          children: ['kerchief', 'shirt', 'pants'].map((cat) {
            final list = items[cat] ?? [];
            return Column(
              children: [
                Text(cat.toUpperCase(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (list.isNotEmpty)
                  cs.CarouselSlider(
                    items: list.map((i) => Image.network('${AppConfig.baseUrl}/items/uploads/${i.filename}', fit: BoxFit.cover)).toList(),
                    options: cs.CarouselOptions(height: 200, enlargeCenterPage: true, enableInfiniteScroll: false),
                  )
                else
                  Text('No items'),
                SizedBox(height: 20),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
