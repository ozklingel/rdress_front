import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PlacesService {
  final String _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY']!;

  Future<List<String>> getAutocomplete(String input) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$_apiKey',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final predictions = data['predictions'] as List;
      return predictions.map((p) => p['description'] as String).toList();
    } else {
      return [];
    }
  }

  Future<LatLng?> getPlaceCoordinates(String address) async {
    // Optionally use Google Places Details API or Geocoding API
    final response = await http.get(
      Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=YOUR_GOOGLE_API_KEY',
      ),
    );

    final json = jsonDecode(response.body);
    if (json['status'] == 'OK') {
      final location = json['results'][0]['geometry']['location'];
      return LatLng(location['lat'], location['lng']);
    }
    return null;
  }
}
