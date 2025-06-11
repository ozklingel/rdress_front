import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parkit_front/models/ParkingPlace.dart';
import 'package:parkit_front/services/owner_service.dart';
import 'package:parkit_front/views/chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ResultListScreen extends StatelessWidget {
  final List<ParkingPlace> results;

  const ResultListScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Parking Places')),
      body:
          results.isEmpty
              ? const Center(child: Text('No results found.'))
              : ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  return ListTile(
                    title: Text(item.address),
                    subtitle: Text(
                      'Lat: ${item.latitude.toStringAsFixed(4)}, '
                      'Lng: ${item.longitude.toStringAsFixed(4)}',
                    ),
                    trailing:
                        item.isConnectedToElectricity
                            ? const Icon(Icons.electrical_services)
                            : null,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  ParkingPlaceDetailScreen(parkingPlace: item),
                        ),
                      );
                    },
                  );
                },
              ),
    );
  }
}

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

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final LatLng position = LatLng(
      parkingPlace.latitude,
      parkingPlace.longitude,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Parking Place Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: position,
                  zoom: 16,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('parkingPlaceMarker'),
                    position: position,
                    infoWindow: InfoWindow(title: parkingPlace.address),
                  ),
                },
                zoomControlsEnabled: false,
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
            ElevatedButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final userJson = prefs.getString('user');
                final decoded = jsonDecode(userJson!);
                var _userId = decoded['id'];
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => ChatScreen(
                          ownerId: parkingPlace.owner,
                          currentUserId:
                              _userId, // Replace this with actual current user ID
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
