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

  Future<List<ParkingPlace>> fetchParkingPlacesByLocation({
    required double latitude,
    required double longitude,
    required DateTime startTime,
    required DateTime endTime,
    required String userId,
  }) async {
    final url = Uri.parse(
      '${AppConfig.baseUrl}/parking_place/searchByCoordinatot'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&user_id=$userId'
      '&start_time=${startTime.toIso8601String()}'
      '&end_time=${endTime.toIso8601String()}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => ParkingPlace.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch parking places: ${response.body}');
    }
  }
}
