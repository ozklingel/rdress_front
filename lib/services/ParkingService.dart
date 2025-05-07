// lib/services/parking_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ParkingPlace.dart';

class ParkingService {
  final String baseUrl = 'http://127.0.0.1:5000';

  Future<List<ParkingPlace>> fetchParkingPlaces({String? address}) async {
    final query = address != null ? '?address=$address' : '';
    print(Uri.parse('$baseUrl/owner$query'));
    final response = await http.get(Uri.parse('$baseUrl/owner$query'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      print(data);
      return data.map((e) => ParkingPlace.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch parking places');
    }
  }

  
  // Method to fetch parking places by address
  Future<List<ParkingPlace>> filterParkingPlaces(String address) async {
    final url = Uri.parse('$baseUrl/driver/search?address=$address');
    
    // Make the GET request
    final response = await http.get(url);

    // Check if the response status is OK (200)
    if (response.statusCode == 200) {
      // Parse the response body
      List<dynamic> jsonResponse = json.decode(response.body);

      // Map the JSON response to List of ParkingPlace
      return jsonResponse
          .map((data) => ParkingPlace.fromJson(data))
          .toList();
    } else {
      // If the response is not OK, throw an error
      throw Exception('Failed to load parking places');
    }
  }
   Future<void> addParkingPlace(ParkingPlace place) async {
    final response = await http.post(
      Uri.parse('$baseUrl/owner/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'address': place.address,
        'owner': place.owner,
        'time_period': place.timePeriod,
        'is_connected_to_electricity': place.isConnectedToElectricity,
        'latitude': place.latitude,
        'longitude': place.longitude,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add parking place');
    }
  }

}

 
