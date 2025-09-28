import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:parkit_front/models/user.dart';
import '../../services/api_service.dart';

class AddItemScreen extends StatefulWidget {
  final String? userId;
  AddItemScreen({required this.userId, required User user});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  String? selectedCategory;
  File? imageFile;
  final ImagePicker picker = ImagePicker();
final categories = [
  'kerchief',
  'shirt',
  'pants',
  'dress',
  'shoes',
  'jacket',
  'hat',
  'bag',
  'beauty',
  'accessories',
  'other',
];

  Future pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => imageFile = File(pickedFile.path));
  }

  void upload() async {
    if (imageFile != null && selectedCategory != null) {
      final success = await ApiService.uploadClothingItem(widget.userId, selectedCategory!, imageFile!);
      if (success) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uploaded!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Item')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              hint: Text('Select Category'),
              value: selectedCategory,
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => selectedCategory = val),
            ),
            SizedBox(height: 10),
            ElevatedButton(onPressed: pickImage, child: Text('Pick Image')),
            if (imageFile != null) Image.file(imageFile!, height: 150),
            SizedBox(height: 10),
            ElevatedButton(onPressed: upload, child: Text('Upload'))
          ],
        ),
      ),
    );
  }
}
