
import 'package:flutter/material.dart';
import 'package:parkit_front/models/ParkingPlace.dart';
import 'package:parkit_front/views/search/ParkingPlaceDetailScreen.dart';

class ResultListScreen extends StatelessWidget {
  final List<ParkingPlace> results;

  const ResultListScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            }
          ),title: const Text('חניות פנויות באזור  ')),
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
