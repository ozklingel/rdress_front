// lib/services/parking_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ParkingPlace.dart';

class ParkingService {
  final String baseUrl = 'http://192.168.178.113:5000'; //10.0.2.2//172.23.240.1

 



  Future<void> addParkingPlace(ParkingPlace place) async {
    final url = Uri.parse('https://your-api-endpoint.com/parking_place/add');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(place.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create parking place: ${response.body}');
    }
  }
}
