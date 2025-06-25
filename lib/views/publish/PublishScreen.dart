// unchanged imports
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:parkit_front/services/userService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/ParkingPlace.dart';
import '../../services/ParkingService.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:parkit_front/const/constants.dart';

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
  GoogleMapController? _mapController;
  DateTime? _startTime;
  DateTime? _endTime;
  final FocusNode _addressFocusNode = FocusNode();
  final GlobalKey _addressKey = GlobalKey();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<dynamic> _placePredictions = [];
  static String googlePlacesApiKey = dotenv.env['GOOGLE_PLACES_API_KEY']!;
  Timer? _debounce;

  late String _userId = "";
  final TextEditingController _groupSearchController = TextEditingController();
  List<Map<String, dynamic>> _groupSuggestions = [];
  bool _showGroupSuggestions = false;
  Map<String, dynamic>? _selectedGroup;
  final TextEditingController _descriptionController = TextEditingController();
  File? _selectedImage;
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _ownerController.dispose();
    _timePeriodController.dispose();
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
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    final decoded = jsonDecode(userJson!);
    setState(() {
      _userId = decoded['id'];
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

        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLng(LatLng(lat, lng)),
          );
        }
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
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
    );
    if (date == null) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? DateTime.now()),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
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
                      title: Text(
                        prediction['description'],
                        textDirection: TextDirection.rtl,
                      ),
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
                      icon: Icon(Icons.close),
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
              color: Colors.white,
            ),
            child: ListView.builder(
              itemCount: _groupSuggestions.length,
              itemBuilder: (context, index) {
                final group = _groupSuggestions[index];
                return ListTile(
                  title: Text(group['name'], textAlign: TextAlign.right),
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

  @override
  Widget build(BuildContext context) {
    if (_userId.isEmpty)
      return const Center(child: CircularProgressIndicator());

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('פרסום חניה')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildGroupAutocomplete(),
                  CompositedTransformTarget(
                    link: _layerLink,
                    child: TextFormField(
                      key: _addressKey,
                      focusNode: _addressFocusNode,
                      controller: _addressController,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'כתובת',
                        suffixIcon: Icon(Icons.search),
                      ),
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'אנא הכנס כתובת'
                                  : null,
                      onChanged: _onAddressChanged,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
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
                                : 'בחר שעת התחלה',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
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
                                : 'בחר שעת סיום',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'תיאור'),
                    maxLines: 3,
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo),
                    label: const Text('בחר תמונה'),
                  ),

                  if (_selectedImage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Image.file(_selectedImage!, height: 150),
                    ),

                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text(
                      'מחובר לחשמל',
                      textAlign: TextAlign.right,
                    ),
                    value: _isConnectedToElectricity,
                    onChanged:
                        (val) =>
                            setState(() => _isConnectedToElectricity = val),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'הקש על המפה לבחירת מיקום:',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: GoogleMap(
                      onMapCreated: (controller) => _mapController = controller,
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
                    'מיקום נבחר: (${_latitude?.toStringAsFixed(6)}, ${_longitude?.toStringAsFixed(6)})',
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate() &&
                          _latitude != null &&
                          _longitude != null &&
                          _startTime != null &&
                          _endTime != null) {
                        final uri = Uri.parse(
                          '${AppConfig.baseUrl}/parking_place/create',
                        );
                        var request = http.MultipartRequest('POST', uri);

                        request.fields['address'] = _addressController.text;
                        request.fields['owner_id'] = _userId;
                        request.fields['latitude'] = _latitude.toString();
                        request.fields['longitude'] = _longitude.toString();
                        request.fields['start_time'] =
                            _startTime!.toIso8601String();
                        request.fields['end_time'] =
                            _endTime!.toIso8601String();
                        request.fields['is_connected_to_electricity'] =
                            _isConnectedToElectricity.toString();
                        request.fields['description'] =
                            _descriptionController.text;

                        if (_selectedGroup != null) {
                          request.fields['group_id'] = _selectedGroup!['id'];
                        }

                        if (_selectedImage != null) {
                          request.files.add(
                            await http.MultipartFile.fromPath(
                              'image',
                              _selectedImage!.path,
                            ),
                          );
                        }

                        final response = await request.send();

                        if (response.statusCode == 201) {
                          if (mounted) Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: const Text('הצלחה'),
                                  content: const Text(
                                    'מקום החניה פורסם בהצלחה!',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed:
                                          () => Navigator.of(context).pop(),
                                      child: const Text('אישור'),
                                    ),
                                  ],
                                ),
                          );
                        } else {
                          final respStr = await response.stream.bytesToString();
                          showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: const Text('שגיאה'),
                                  content: Text('נכשל בשליחה: $respStr'),
                                  actions: [
                                    TextButton(
                                      onPressed:
                                          () => Navigator.of(context).pop(),
                                      child: const Text('סגור'),
                                    ),
                                  ],
                                ),
                          );
                        }
                      }
                    },
                    child: const Text('שלח'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
