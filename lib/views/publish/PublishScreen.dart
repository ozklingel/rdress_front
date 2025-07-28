import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/userService.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http_parser/http_parser.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _groupSearchController = TextEditingController();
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

  List<Map<String, dynamic>> _groupSuggestions = [];
  bool _showGroupSuggestions = false;
  Map<String, dynamic>? _selectedGroup;
  Uint8List? _selectedImageBytes;
  XFile? _selectedImageFile;
  final MapController _mapController = MapController();

  // Define theme colors
  final Color primaryColor = const Color(0xFF008080);
  final Color secondaryColor = const Color(0xFF004C4C);
  final Color backgroundColor = Colors.white;
  final Color textColor = Colors.black87;
  final Color inputFillColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    final selectedLatLng = LatLng(_latitude!, _longitude!);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: primaryColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text(
            'פרסום חניה',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: selectedLatLng,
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
                      point: selectedLatLng,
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

            // Draggable bottom sheet with form
            DraggableScrollableSheet(
              initialChildSize: 0.42,
              minChildSize: 0.22,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            margin: const EdgeInsets.only(bottom: 15),
                          ),
                        ),
                        CompositedTransformTarget(
                          link: _layerLink,
                          child: TextFormField(
                            key: _addressKey,
                            focusNode: _addressFocusNode,
                            controller: _addressController,
                            textAlign: TextAlign.right,
                            decoration: InputDecoration(
                              labelText: 'כתובת',
                              suffixIcon: Icon(
                                Icons.search,
                                color: primaryColor,
                              ),
                              filled: true,
                              fillColor: inputFillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              labelStyle: TextStyle(color: secondaryColor),
                            ),
                            validator:
                                (value) =>
                                    value == null || value.isEmpty
                                        ? 'אנא הכנס כתובת'
                                        : null,
                            onChanged: _onAddressChanged,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildGroupAutocomplete(),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () async {
                                  final picked = await _pickDateTime(
                                    context,
                                    _startTime,
                                  );
                                  if (picked != null)
                                    setState(() => _startTime = picked);
                                },
                                child: Text(
                                  _startTime != null
                                      ? 'התחלה: ${_startTime!.toLocal()}'
                                      : 'בחר התחלה',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () async {
                                  final picked = await _pickDateTime(
                                    context,
                                    _endTime,
                                  );
                                  if (picked != null)
                                    setState(() => _endTime = picked);
                                },
                                child: Text(
                                  _endTime != null
                                      ? 'סיום: ${_endTime!.toLocal()}'
                                      : 'בחר סיום',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 2,
                          textAlign: TextAlign.right,
                          decoration: InputDecoration(
                            labelText: 'תיאור',
                            filled: true,
                            fillColor: inputFillColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            labelStyle: TextStyle(color: secondaryColor),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: pickImage,
                          icon: const Icon(Icons.photo, color: Colors.white),
                          label: const Text(
                            'בחר תמונה',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        if (_selectedImageBytes != null) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _selectedImageBytes!,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SwitchListTile(
                          title: Text(
                            'מחובר לחשמל',
                            style: TextStyle(
                              color: secondaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          value: _isConnectedToElectricity,
                          activeColor: primaryColor,
                          onChanged:
                              (val) => setState(
                                () => _isConnectedToElectricity = val,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'מיקום נבחר: (${_latitude?.toStringAsFixed(6)}, ${_longitude?.toStringAsFixed(6)})',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: secondaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _handleSubmit,
                          child: const Text(
                            'שלח',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate() &&
        _latitude != null &&
        _longitude != null &&
        _startTime != null &&
        _endTime != null) {
      final uri = Uri.parse(
        '${AppConfig.baseUrl}${AppConfig.parking_place_create}',
      );

      var request = http.MultipartRequest('POST', uri);
      request.fields['address'] = _addressController.text;
      request.fields['owner_id'] = CacheHelper.getUserId()!;
      request.fields['latitude'] = _latitude.toString();
      request.fields['longitude'] = _longitude.toString();
      request.fields['start_time'] = _startTime!.toIso8601String();
      request.fields['end_time'] = _endTime!.toIso8601String();
      request.fields['is_connected_to_electricity'] =
          _isConnectedToElectricity.toString();
      request.fields['description'] = _descriptionController.text;

      if (_selectedGroup != null) {
        request.fields['group_id'] = _selectedGroup!['id'];
      }

      // Handle image upload
      if (_selectedImageFile != null) {
        if (kIsWeb) {
          final imageBytes = await _selectedImageFile!.readAsBytes();
          final filename = _selectedImageFile!.name;

          request.files.add(
            http.MultipartFile.fromBytes(
              'images',
              imageBytes,
              filename: filename,
              contentType: MediaType('image', 'png'),
            ),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath(
              'images',
              _selectedImageFile!.path,
            ),
          );
        }
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        if (mounted) {
          showDialog(
            context: context,
            builder:
                (context) => const AlertDialog(
                  title: Text('הצלחה'),
                  content: Text('מקום החניה פורסם בהצלחה!'),
                ),
          );
        }
      } else {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('שגיאה'),
                content: Text('נכשל בשליחה: $respStr'),
              ),
        );
      }
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageFile = image;
      });
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _descriptionController.dispose();
    _groupSearchController.dispose();
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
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

  void _onMapTap(LatLng position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  Future<void> _fetchPlacePredictions(String input) async {
    if (input.isEmpty) return;

    final String url =
        '${AppConfig.baseUrl}${AppConfig.parking_place_google_map_autocomplete}${Uri.encodeComponent(input)}';

    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);
      _placePredictions = json['status'] == 'OK' ? json['predictions'] : [];
    } catch (_) {
      _placePredictions = [];
    }

    _updateOverlay();
  }

  Future<void> _selectPlace(String placeId, String description) async {
    _removeOverlay();
    final String url =
        '${AppConfig.baseUrl}${AppConfig.parking_place_google_map_details}$placeId';

    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);
      if (json['status'] == 'OK') {
        final location = json['result']['geometry']['location'];
        setState(() {
          _addressController.text = description;
          _latitude = location['lat'];
          _longitude = location['lng'];
          _mapController.move(LatLng(_latitude!, _longitude!), 14);
        });
      }
    } catch (_) {
      showDialog(
        context: context,
        builder:
            (context) => const AlertDialog(
              title: Text('שגיאה'),
              content: Text('אירעה שגיאה בקבלת כתובת'),
            ),
      );
    }
  }

  void _onAddressChanged(String input) {
    _debounce?.cancel();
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
                      title: Text(
                        prediction['description'],
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: secondaryColor),
                      ),
                      onTap:
                          () => _selectPlace(
                            prediction['place_id'],
                            prediction['description'],
                          ),
                    );
                  },
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildGroupAutocomplete() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _groupSearchController,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            labelText: 'בחר קבוצה לפרסום (לא חובה)',
            suffixIcon:
                _showGroupSuggestions
                    ? IconButton(
                      icon: Icon(Icons.close, color: primaryColor),
                      onPressed: () {
                        setState(() {
                          _groupSearchController.clear();
                          _groupSuggestions.clear();
                          _showGroupSuggestions = false;
                          _selectedGroup = null;
                        });
                      },
                    )
                    : null,
            filled: true,
            fillColor: inputFillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            labelStyle: TextStyle(color: secondaryColor),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          validator: (_) => null, // optional
          onChanged: (val) async {
            if (val.length < 2) {
              setState(() {
                _groupSuggestions = [];
                _showGroupSuggestions = false;
                _selectedGroup = null;
              });
              return;
            }
            final groups = await searchGroupsByName(val);
            setState(() {
              _groupSuggestions = groups;
              _showGroupSuggestions = groups.isNotEmpty;
              _selectedGroup = null;
            });
          },
        ),
        if (_showGroupSuggestions)
          Container(
            height: 150,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              itemCount: _groupSuggestions.length,
              itemBuilder: (context, index) {
                final group = _groupSuggestions[index];
                return ListTile(
                  title: Text(
                    group['name'],
                    textAlign: TextAlign.right,
                    style: TextStyle(color: secondaryColor),
                  ),
                  onTap: () {
                    setState(() {
                      _groupSearchController.text = group['name'];
                      _selectedGroup = group;
                      _showGroupSuggestions = false;
                      _groupSuggestions = [];
                    });
                  },
                );
              },
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
