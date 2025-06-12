import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parkit_front/models/ParkingPlace.dart';
import 'package:parkit_front/services/owner_service.dart';
import 'package:parkit_front/views/search/ParkingPlaceDetailScreen.dart';
import 'package:parkit_front/views/chat/chat_screen.dart';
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

