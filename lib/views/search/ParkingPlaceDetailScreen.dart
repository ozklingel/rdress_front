import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:parkit_front/CacheHelper.dart';
import 'package:parkit_front/models/ParkingPlace.dart';
import 'package:parkit_front/services/owner_service.dart';
import 'package:parkit_front/views/search/ParkingPlaceDetailScreen.dart';
import 'package:parkit_front/views/chat/chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ParkingPlaceDetailScreen extends StatelessWidget {
  final ParkingPlace parkingPlace;

  const ParkingPlaceDetailScreen({super.key, required this.parkingPlace});

  Future<void> _contactOwnerViaWhatsApp(BuildContext context) async {
    final phone = await OwnerService.fetchPhoneNumber(parkingPlace.owner);

    if (phone == null) {
      _showError(context, 'Failed to get phone number');
      return;
    }

    final Uri whatsappUrl = Uri.parse('https://wa.me/$phone');
    print(whatsappUrl);
    try {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      _showError(context, 'Could not launch WhatsApp');
    }
  }

  Future<void> _sendNotificationToOwner(
    BuildContext context,
    userId,
    parkingPlaceId,
  ) async {
    final success = await OwnerService.sendNotificationToOwner(
      parkingPlace.owner,
      userId,
      parkingPlaceId,
    );

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('הנוטיפיקציה נשלחה בהצלחה')));
    } else {
      _showError(context, 'שליחת הנוטיפיקציה נכשלה');
    }
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final LatLng position = LatLng(
      parkingPlace.latitude,
      parkingPlace.longitude,
    );
    final userId = CacheHelper.getUserId();

    return Scaffold(
      appBar: AppBar(title: const Text('Parking Place Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              child: FlutterMap(
                options: MapOptions(
                  center: position,
                  zoom: 16,
                  interactiveFlags: InteractiveFlag.all,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                    userAgentPackageName: 'com.example.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: position,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Address: ${parkingPlace.address}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Start Time: ${parkingPlace.startTime}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'End Time: ${parkingPlace.endTime}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Electricity: ${parkingPlace.isConnectedToElectricity ? "Yes" : "No"}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text('Call Owner (WhatsApp)'),
                onPressed: () => _contactOwnerViaWhatsApp(context),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.notifications),
                label: const Text('שלח נוטיפיקציה לבעל המקום'),
                onPressed:
                    () => _sendNotificationToOwner(
                      context,
                      userId,
                      parkingPlace.id,
                    ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                var _userId = userId;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => ChatScreen(
                          ownerId: parkingPlace.owner,
                          currentUserId:
                              _userId ??
                              '', // Replace this with actual current user ID
                        ),
                  ),
                );
              },
              child: const Text('Chat with Owner'),
            ),
          ],
        ),
      ),
    );
  }
}
