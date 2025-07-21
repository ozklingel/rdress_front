import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/views/common/ParkingPlaceDetailsScreen.dart';
import 'package:parkit_front/views/grouping/AllGroupsPage.dart';
import 'package:parkit_front/views/grouping/MyGroupsPage.dart';

class MyParkingPlacesScreen extends StatelessWidget {
  final String ownerId;

  const MyParkingPlacesScreen({super.key, required this.ownerId});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('החניות שלי'),
      ),
      body:
      
      
       FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchParkingPlaces(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('שגיאה: ${snapshot.error}'));
          }
          final places = snapshot.data!;
          if (places.isEmpty) {
            return const Center(child: Text('אין חניות לפרסום'));
          }
          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index];
              return ListTile(
                title: Text(place['address'] ?? 'ללא כתובת'),
                subtitle: Text('מתחיל: ${place['start_time'] ?? ''}'),
                trailing: Icon(
                  place['is_connected_to_electricity'] == true
                      ? Icons.electrical_services
                      : Icons.electric_bolt_outlined,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ParkingPlaceDetailsScreen(place: place),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
  void _navigateToMyGroups(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MyGroupsPage()),
  );
}

void _navigateToAllGroups(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AllGroupsPage()),
  );
}

  Future<List<Map<String, dynamic>>> fetchParkingPlaces() async {
    final url = Uri.parse(
      '${AppConfig.baseUrl}${AppConfig.parking_place_by_user}$ownerId',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load parking places');
    }
  }
}


