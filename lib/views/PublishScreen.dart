import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/ParkingPlace.dart';
import '../services/ParkingService.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _ownerController = TextEditingController();

  DateTime? _startTime;
  DateTime? _endTime;

  double? _latitude = 37.7749;
  double? _longitude = -122.4194;
  bool _isConnectedToElectricity = false;

  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final FocusNode _addressFocusNode = FocusNode();
  final GlobalKey _addressKey = GlobalKey();

  List<dynamic> _placePredictions = [];
  Timer? _debounce;

  // Insert your API key directly here (or manage securely in prod)
  static const String googlePlacesApiKey = 'YOUR_GOOGLE_PLACES_API_KEY';

  @override
  void dispose() {
    _addressController.dispose();
    _ownerController.dispose();
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  Future<void> _fetchPlacePredictions(String input) async {
    if (input.isEmpty) {
      _placePredictions = [];
      _updateOverlay();
      return;
    }

    final String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=${Uri.encodeComponent(input)}'
        '&key=$googlePlacesApiKey'
        '&types=address';

    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);
      if (json['status'] == 'OK') {
        _placePredictions = json['predictions'];
      } else {
        _placePredictions = [];
      }
    } catch (e) {
      _placePredictions = [];
    }

    _updateOverlay();
  }

  Future<void> _selectPlace(String placeId, String description) async {
    _removeOverlay();

    final String url =
        'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId'
        '&key=$googlePlacesApiKey';

    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);
      if (json['status'] == 'OK') {
        final location = json['result']['geometry']['location'];
        final lat = location['lat'];
        final lng = location['lng'];

        setState(() {
          _addressController.text = description;
          _latitude = lat;
          _longitude = lng;
          _placePredictions = [];
        });
      }
    } catch (_) {}
  }

  void _updateOverlay() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overlayEntry?.remove();
      if (_placePredictions.isNotEmpty && _addressFocusNode.hasFocus) {
        _overlayEntry = _createOverlayEntry();
        Overlay.of(context)?.insert(_overlayEntry!);
      } else {
        _overlayEntry = null;
      }
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _onAddressChanged(String input) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _fetchPlacePredictions(input);
    });
  }

  Future<DateTime?> _pickDateTime(BuildContext context, DateTime? initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? DateTime.now()),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = _addressKey.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        left: offset.dx,
        top: offset.dy + size.height + 5.0,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0.0, size.height + 5),
          child: Material(
            elevation: 4.0,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _placePredictions.length,
              itemBuilder: (context, index) {
                final prediction = _placePredictions[index];
                return ListTile(
                  title: Text(prediction['description']),
                  onTap: () {
                    _selectPlace(prediction['place_id'], prediction['description']);
                    _addressFocusNode.unfocus();
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _addressFocusNode.addListener(() {
      if (!_addressFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 200), _removeOverlay);
      } else if (_addressController.text.isNotEmpty) {
        _fetchPlacePredictions(_addressController.text);
      }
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
                CompositedTransformTarget(
                  link: _layerLink,
                  child: TextFormField(
                    key: _addressKey,
                    focusNode: _addressFocusNode,
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter address' : null,
                    onChanged: _onAddressChanged,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _ownerController,
                  decoration: const InputDecoration(labelText: 'Owner UUID'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter owner' : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final picked = await _pickDateTime(context, _startTime);
                          if (picked != null) setState(() => _startTime = picked);
                        },
                        child: Text(_startTime != null
                            ? 'Start: ${_startTime!.toLocal()}'
                            : 'Pick Start Time'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final picked = await _pickDateTime(context, _endTime);
                          if (picked != null) setState(() => _endTime = picked);
                        },
                        child: Text(_endTime != null
                            ? 'End: ${_endTime!.toLocal()}'
                            : 'Pick End Time'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  title: const Text('Connected to Electricity'),
                  value: _isConnectedToElectricity,
                  onChanged: (val) =>
                      setState(() => _isConnectedToElectricity = val),
                ),
                const SizedBox(height: 16),
                const Text('Tap on map to set location:'),
                SizedBox(
                  height: 200,
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(_latitude!, _longitude!),
                      zoom: 14,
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
                Text(
                  'Selected: (${_latitude?.toStringAsFixed(6)}, ${_longitude?.toStringAsFixed(6)})',
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() &&
                        _latitude != null &&
                        _longitude != null &&
                        _startTime != null &&
                        _endTime != null) {
                      final place = ParkingPlace(
                        address: _addressController.text,
                        owner: _ownerController.text,
                        startTime: _startTime!.toIso8601String(),
                        endTime: _endTime!.toIso8601String(),
                        isConnectedToElectricity: _isConnectedToElectricity,
                        latitude: _latitude!,
                        longitude: _longitude!,
                      );
                      await ParkingService().addParkingPlace(place);
                      if (mounted) Navigator.pop(context);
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
