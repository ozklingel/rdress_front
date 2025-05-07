// lib/views/publish_screen.dart
import 'package:flutter/material.dart';
import '../models/ParkingPlace.dart';
import '../services/ParkingService.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _ownerController = TextEditingController();
  final _timePeriodController = TextEditingController();
  double? _latitude = 37.7749;
  double? _longitude = -122.4194;
  bool _isConnectedToElectricity = false;

  void _onMapTap(LatLng position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publish Parking')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (value) => value!.isEmpty ? 'Enter address' : null,
                ),
                TextFormField(
                  controller: _ownerController,
                  decoration: const InputDecoration(labelText: 'Owner'),
                  validator: (value) => value!.isEmpty ? 'Enter owner' : null,
                ),
                TextFormField(
                  controller: _timePeriodController,
                  decoration: const InputDecoration(labelText: 'Time Period'),
                ),
                SwitchListTile(
                  title: const Text('Connected to Electricity'),
                  value: _isConnectedToElectricity,
                  onChanged:
                      (val) => setState(() => _isConnectedToElectricity = val),
                ),
                const SizedBox(height: 16),
                const Text('Tap on map to set location:'),
                SizedBox(
                  height: 200,
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(_latitude!, _longitude!),
                      zoom: 10,
                    ),
                    onTap: _onMapTap,
                    markers: {
                      Marker(
                        markerId: const MarkerId('selected-location'),
                        position: LatLng(_latitude!, _longitude!),
                      ),
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text('Selected: ($_latitude, $_longitude)'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() &&
                        _latitude != null &&
                        _longitude != null) {
                      final place = ParkingPlace(
                        id: '',
                        address: _addressController.text,
                        owner: _ownerController.text,
                        timePeriod: _timePeriodController.text,
                        isConnectedToElectricity: _isConnectedToElectricity,
                        latitude: _latitude!,
                        longitude: _longitude!,
                      );
                      await ParkingService().addParkingPlace(place);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
