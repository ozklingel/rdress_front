// lib/views/parking_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:parkit_front/models/ParkingPlace.dart';

class ParkingDetailScreen extends StatelessWidget {
  final ParkingPlace place;

  const ParkingDetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(place.owner)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Address: ${place.address}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Latitude: ${place.latitude}'),
            Text('Longitude: ${place.longitude}'),
            // Add more fields if available
          ],
        ),
      ),
    );
  }
}
