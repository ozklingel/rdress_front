// lib/views/publish_screen.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/services/ParkingService.dart';
import 'package:parkit_front/views/search/ResultListScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<FilterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  double? _latitude = 32.0853;
  double? _longitude = 34.7818;

  bool _isConnectedToElectricity = false;
  DateTime? _startTime;
  DateTime? _endTime;
  final FocusNode _addressFocusNode = FocusNode();
  final GlobalKey _addressKey = GlobalKey();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<dynamic> _placePredictions = [];
  Timer? _debounce;
  late String _userId = "";
  bool _isLoading = false;
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    if (_userId == "") {
      return const Center(child: CircularProgressIndicator());
    }

    final selectedLatLng = LatLng(_latitude!, _longitude!);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text('חיפוש חניה'),
        ),
        body: Stack(
          children: [
            // Full screen map
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: LatLng(_latitude!, _longitude!),
                zoom: 14.0,
                onTap: (tapPosition, latlng) => _onMapTap(latlng),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.parkit',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(_latitude!, _longitude!),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Draggable bottom sheet with the form
            DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.2,
              maxChildSize: 0.85,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 10),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CompositedTransformTarget(
                              link: _layerLink,
                              child: TextFormField(
                                key: _addressKey,
                                focusNode: _addressFocusNode,
                                controller: _addressController,
                                decoration: const InputDecoration(
                                  labelText: 'כתובת',
                                  suffixIcon: Icon(Icons.search),
                                ),
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'אנא הזן כתובת'
                                            : null,
                                onChanged: _onAddressChanged,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.access_time),
                                    onPressed: () async {
                                      final picked = await _pickDateTime(
                                        context,
                                        _startTime,
                                      );
                                      if (picked != null)
                                        setState(() => _startTime = picked);
                                    },
                                    label: Text(
                                      _startTime != null
                                          ? 'התחלה: ${_startTime!.toLocal()}'
                                          : 'בחר זמן התחלה',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.access_time_filled),
                                    onPressed: () async {
                                      final picked = await _pickDateTime(
                                        context,
                                        _endTime,
                                      );
                                      if (picked != null)
                                        setState(() => _endTime = picked);
                                    },
                                    label: Text(
                                      _endTime != null
                                          ? 'סיום: ${_endTime!.toLocal()}'
                                          : 'בחר זמן סיום',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text('מחובר לחשמל'),
                              value: _isConnectedToElectricity,
                              onChanged:
                                  (val) => setState(
                                    () => _isConnectedToElectricity = val,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'מיקום נבחר: (${_latitude?.toStringAsFixed(6)}, ${_longitude?.toStringAsFixed(6)})',
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: ElevatedButton.icon(
                                icon:
                                    _isLoading
                                        ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : const Icon(Icons.send),
                                label: Text(_isLoading ? '' : 'שלח'),
                                onPressed:
                                    _isLoading
                                        ? null
                                        : () async {
                                          if (!_formKey.currentState!
                                                  .validate() ||
                                              _latitude == null ||
                                              _longitude == null ||
                                              _startTime == null ||
                                              _endTime == null) {
                                            return;
                                          }
                                          setState(() => _isLoading = true);
                                          try {
                                            final parkingService =
                                                ParkingService();
                                            final results = await parkingService
                                                .fetchParkingPlacesByLocation(
                                                  latitude: _latitude!,
                                                  longitude: _longitude!,
                                                  startTime: _startTime!,
                                                  endTime: _endTime!,
                                                  userId: _userId,
                                                );
                                            if (!mounted) return;
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (_) => ResultListScreen(
                                                      results: results,
                                                    ),
                                              ),
                                            );
                                          } catch (e) {
                                            if (mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'שגיאה: ${e.toString()}',
                                                  ),
                                                ),
                                              );
                                            }
                                          } finally {
                                            if (mounted)
                                              setState(
                                                () => _isLoading = false,
                                              );
                                          }
                                        },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUser();

    _addressFocusNode.addListener(() {
      if (!_addressFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 200), () {
          _removeOverlay();
        });
      } else if (_addressController.text.isNotEmpty) {
        _fetchPlacePredictions(_addressController.text);
      }
    });
  }

  Future<void> _loadUser() async {
    final userId = CacheHelper.getUserId();
    setState(() {
      _userId = userId!;
    });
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
        '${AppConfig.baseUrl}/parking_place/google_map/autocomplete?input=${Uri.encodeComponent(input)}';

    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);

      if (json['status'] == 'OK') {
        _placePredictions = json['predictions'];
      } else {
        _placePredictions = [];
      }
    } catch (e) {
      debugPrint('Error fetching predictions: $e');
      _placePredictions = [];
    }

    _updateOverlay();
  }

  Future<void> _selectPlace(String placeId, String description) async {
    _removeOverlay();

    final String url =
        '${AppConfig.baseUrl}/parking_place/google_map/details?place_id=$placeId';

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

        _mapController.move(LatLng(lat, lng), 14.0); // 👈 Move the map
      }
    } catch (e) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('שגיאה'),
              content: Text('אירעה שגיאה:\n$e'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('אישור'),
                ),
              ],
            ),
      );
    }
  }

  void _onAddressChanged(String input) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _fetchPlacePredictions(input);
    });
  }

  Future<DateTime?> _pickDateTime(
    BuildContext context,
    DateTime? initial,
  ) async {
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

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox =
        _addressKey.currentContext!.findRenderObject() as RenderBox;
    var size = renderBox.size;
    var offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder:
          (context) => Positioned(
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
                        _selectPlace(
                          prediction['place_id'],
                          prediction['description'],
                        );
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
}
