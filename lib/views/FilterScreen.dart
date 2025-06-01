import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final TextEditingController _addressController = TextEditingController();
  final String _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY']!;
  GoogleMapController? _mapController;
  LatLng _selectedLocation = const LatLng(37.7749, -122.4194); // Default
  List<Map<String, dynamic>> _parkingPlaces = [];

  Future<void> _getCoordinatesFromAddress(String address) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$_apiKey',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'];
      if (results.isNotEmpty) {
        final location = results[0]['geometry']['location'];
        setState(() {
          _selectedLocation = LatLng(location['lat'], location['lng']);
        });
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(_selectedLocation),
        );
      }
    }
  }

  Future<void> _fetchParkingPlaces() async {
    final lat = _selectedLocation.latitude;
    final lng = _selectedLocation.longitude;

    final url = Uri.parse('https://yourapi.com/parking?lat=$lat&lng=$lng');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      setState(() {
        _parkingPlaces = List<Map<String, dynamic>>.from(data);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load parking places')),
      );
    }
  }

  void _onMapTap(LatLng latLng) {
    setState(() {
      _selectedLocation = latLng;
    });
    _mapController?.animateCamera(CameraUpdate.newLatLng(latLng));
  }

  Future<void> _onSubmit() async {
    if (_addressController.text.isNotEmpty) {
      await _getCoordinatesFromAddress(_addressController.text);
    }
    await _fetchParkingPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Parking')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Enter Address',
              ),
            ),
          ),
          SizedBox(
            height: 250,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _selectedLocation,
                zoom: 14,
              ),
              onMapCreated: (controller) => _mapController = controller,
              onTap: _onMapTap,
              markers: {
                Marker(
                  markerId: const MarkerId('selected-location'),
                  position: _selectedLocation,
                ),
              },
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _onSubmit,
            child: const Text('Submit'),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: _parkingPlaces.length,
              itemBuilder: (context, index) {
                final place = _parkingPlaces[index];
                return ListTile(
                  title: Text(place['address'] ?? 'No address'),
                  subtitle: Text('Owner: ${place['owner'] ?? 'Unknown'}'),
                  trailing: place['isConnectedToElectricity'] == true
                      ? const Icon(Icons.electric_car, color: Colors.green)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
