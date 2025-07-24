import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/views/common/UserDetailsScreen.dart';

class NotificationDetailScreen extends StatefulWidget {
  final String? parkingPlaceId;
  final String? title;
  final String? asker_id;

  const NotificationDetailScreen({
    super.key,
    this.parkingPlaceId,
    this.title,
    this.asker_id,
  });

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  bool _isLoading = false;
  String? _message;
  Map<String, dynamic>? _parkingData;
  String? _catcherUsername;
  bool _isFetchingDetails = true;
  bool isGroupRequest = false;

  @override
  Widget build(BuildContext context) {
    isGroupRequest = widget.title!.contains('בקשה חדשה להצטרפות לקבוצ');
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
          title: const Text('פרטי התראה'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              _isFetchingDetails
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_parkingData != null) ...[
                          _buildParkingDetailRow(
                            'כתובת',
                            Text(_parkingData!['address'] ?? 'לא זמין'),
                          ),
                          if (_parkingData!['caught_by'] != null)
                            _buildParkingDetailRow(
                              'מבקש',
                              GestureDetector(
                                onTap:
                                    () => _navigateToUserDetails(
                                      _parkingData!['caught_by'],
                                    ),
                                child: Text(
                                  _catcherUsername ?? 'משתמש',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          _buildParkingDetailRow(
                            'קו רוחב',
                            Text(
                              _parkingData!['latitude']?.toString() ??
                                  'לא זמין',
                            ),
                          ),
                          _buildParkingDetailRow(
                            'קו אורך',
                            Text(
                              _parkingData!['longitude']?.toString() ??
                                  'לא זמין',
                            ),
                          ),
                          _buildParkingDetailRow(
                            'מזהה בעלים',
                            Text(_parkingData!['owner_id'] ?? 'לא זמין'),
                          ),
                          _buildParkingDetailRow(
                            'שעת התחלה',
                            Text(_parkingData!['start_time'] ?? 'לא זמין'),
                          ),
                          _buildParkingDetailRow(
                            'שעת סיום',
                            Text(_parkingData!['end_time'] ?? 'לא זמין'),
                          ),
                          _buildParkingDetailRow(
                            'חיבור לחשמל',
                            Text(
                              _parkingData!['is_connected_to_electricity']
                                  .toString(),
                            ),
                          ),
                          if (_parkingData!['description'] != null)
                            _buildParkingDetailRow(
                              'תיאור',
                              Text(_parkingData!['description']),
                            ),
                          const SizedBox(height: 24),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _approveCatch,
                            child:
                                _isLoading
                                    ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : !isGroupRequest
                                    ? const Text('אישור תפיסת חניה')
                                    : const Text('אישור  הצטרפות לקבוצה'),
                          ),
                        ),
                        if (_message != null) ...[
                          const SizedBox(height: 20),
                          Text(
                            _message!,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color:
                                  _message!.startsWith('✅')
                                      ? Colors.green
                                      : Colors.red,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchParkingDetails();
  }

  Future<void> _fetchParkingDetails() async {
    if (widget.parkingPlaceId == null) return;

    final url = Uri.parse(
      '${AppConfig.baseUrl}${AppConfig.parking_place}${widget.parkingPlaceId}',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _parkingData = data;
        });

        final caughtBy = data['caught_by'];
        if (caughtBy != null) {
          _fetchUsername(caughtBy);
        }
      } else {
        setState(() {
          _message = '❌ נכשל בטעינת פרטי החניה (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _message = '❌ שגיאה בטעינת הפרטים: $e';
      });
    } finally {
      setState(() {
        _isFetchingDetails = false;
      });
    }
  }

  Future<void> _fetchUsername(String userId) async {
    final url = Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        setState(() {
          _catcherUsername = userData['username'];
        });
      }
    } catch (_) {
      // ignore silently
    }
  }

  Future<void> _approveCatch() async {
    if (widget.parkingPlaceId == null || widget.parkingPlaceId!.isEmpty) {
      setState(() => _message = "❌ לא סופק מזהה חניה");
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });
    if (isGroupRequest) {
      final url = Uri.parse(
        '${AppConfig.baseUrl}/users/${widget.parkingPlaceId}/approve-add-member',
      );

      try {
        final _userId = CacheHelper.getUserId();

        final body = <String, dynamic>{
          "user_id": _userId,
          "asker_id": widget.asker_id,
        };

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        );

        if (response.statusCode == 200) {
          setState(() => _message = "✅ המשתמש אושר בהצלחה לקבוצה");
        } else {
          setState(() {
            _message =
                "❌ כשל באישור המשתמש:\n${response.statusCode} ${response.reasonPhrase}\n${response.body}";
          });
        }
      } catch (e) {
        setState(() => _message = "❌ שגיאה: $e");
      } finally {
        setState(() => _isLoading = false);
      }
      return;
    }
    final url = Uri.parse(
      '${AppConfig.baseUrl}${AppConfig.parking_place}${widget.parkingPlaceId}/catch',
    );
    try {
      final _userId = CacheHelper.getUserId();

      final body = <String, dynamic>{};
      if (_userId != null && _userId!.isNotEmpty) {
        body["user_id"] = _userId;
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        setState(() => _message = "✅ החניה נתפסה בהצלחה");
      } else {
        setState(() {
          _message =
              "❌ כשל בתפיסת החניה:\n${response.statusCode} ${response.reasonPhrase}\n${response.body}";
        });
      }
    } catch (e) {
      setState(() => _message = "❌ שגיאה: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildParkingDetailRow(String label, Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Expanded(child: valueWidget),
        ],
      ),
    );
  }

  void _navigateToUserDetails(String userId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserDetailsScreen(userId: userId)),
    );
  }
}
