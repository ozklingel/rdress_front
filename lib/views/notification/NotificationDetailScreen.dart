import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:parkit_front/const/constants.dart'; // Adjust if you have a config file

class NotificationDetailScreen extends StatefulWidget {
  final String? parkingPlaceId;
  final String? userId;

  const NotificationDetailScreen({super.key, this.parkingPlaceId, this.userId});

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  bool _isLoading = false;
  String? _message;

  Future<void> _approveCatch() async {
    if (widget.parkingPlaceId == null || widget.parkingPlaceId!.isEmpty) {
      setState(() => _message = "❌ No Parking Place ID provided");
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    final url = Uri.parse(
      '${AppConfig.baseUrl}/parking_place/${widget.parkingPlaceId}/catch',
    );

    try {
      final body = <String, dynamic>{};
      if (widget.userId != null && widget.userId!.isNotEmpty) {
        body["user_id"] = widget.userId;
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        setState(() => _message = "✅ Parking place caught successfully");
      } else {
        setState(() {
          _message =
              "❌ Failed to catch:\n${response.statusCode} ${response.reasonPhrase}\n${response.body}";
        });
      }
    } catch (e) {
      setState(() => _message = "❌ Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Parking Place ID:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            SelectableText(
              widget.parkingPlaceId ?? 'Not provided',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Caught By User ID:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            SelectableText(
              widget.userId ?? 'Not provided',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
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
                        : const Text('Approve Catch'),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 20),
              Text(
                _message!,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _message!.startsWith('✅') ? Colors.green : Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
