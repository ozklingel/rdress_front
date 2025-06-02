// lib/services/parking_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import '../models/ParkingPlace.dart';

class ParkingService {
  Future<void> addParkingPlace(ParkingPlace place) async {
    final url = Uri.parse('${AppConfig.baseUrl}/parking_place/add');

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
