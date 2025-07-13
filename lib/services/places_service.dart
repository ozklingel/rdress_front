import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:latlong2/latlong.dart'; // use this instead of google_maps_flutter LatLng

class PlacesService {
  final String _apiKey = "AIzaSyDmRKECEvgCu3vpwgMKYI-f87ZaOhQWLxA";//dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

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
    // Use Google Geocoding API
    final response = await http.get(
      Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$_apiKey',
      ),
    );

    final json = jsonDecode(response.body);
    if (json['status'] == 'OK') {
      final location = json['results'][0]['geometry']['location'];
      // Return LatLng from latlong2 package
      return LatLng(location['lat'], location['lng']);
    }
    return null;
  }
}
