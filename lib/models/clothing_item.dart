class ClothingItem {
  String id;
  String category;
  String filename;

  ClothingItem({required this.id, required this.category, required this.filename});

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      category: json['category'],
      filename: json['filename'],
    );
  }
}
