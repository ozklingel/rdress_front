import 'package:flutter/material.dart';

class ParkingPlaceDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> place;

  const ParkingPlaceDetailsScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final DateTime? startTime = DateTime.tryParse(place['start_time'] ?? '');
    final DateTime? endTime = DateTime.tryParse(place['end_time'] ?? '');
    final String? imageUrl = place['image_url'];
    print(place['image_url']);
    return Scaffold(
      appBar: AppBar(title: const Text('פרטי חניה')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (imageUrl != null && imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (context, error, stackTrace) =>
                            const Center(child: Text('לא ניתן לטעון תמונה')),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'כתובת: ${place['address'] ?? 'לא צוינה'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),
              Text(
                'תיאור: ${place['description']?.isNotEmpty == true ? place['description'] : 'אין תיאור'}',
              ),
              const SizedBox(height: 10),
              Text(
                'זמינות מ: ${startTime != null ? startTime.toLocal().toString() : '---'}',
              ),
              const SizedBox(height: 5),
              Text(
                'עד: ${endTime != null ? endTime.toLocal().toString() : '---'}',
              ),
              const SizedBox(height: 10),
              Text(
                'מחובר לחשמל: ${place['is_connected_to_electricity'] == true ? 'כן' : 'לא'}',
              ),
              const SizedBox(height: 10),
              Text('מזהה קבוצה: ${place['group_id'] ?? '---'}'),
              const SizedBox(height: 10),
              if (place['caught_by'] != null)
                Text('נתפס על ידי: ${place['caught_by']}')
              else
                const Text('עדיין פנוי'),
            ],
          ),
        ),
      ),
    );
  }
}
