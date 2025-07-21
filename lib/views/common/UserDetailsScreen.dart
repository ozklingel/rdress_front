import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/views/chat/chat_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  final String userId;

  const UserDetailsScreen({super.key, required this.userId});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  String? _error;

  final String currentUserId = 'CURRENT_USER_ID_HERE'; // ← החלף בזהות המחוברת

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),title: const Text('פרטי המשתמש')),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_userData?['image_url'] != null)
                                Center(
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundImage: NetworkImage(_userData!['image_url']),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              _buildUserDetailRow('שם משתמש', _userData!['username']),
                              _buildUserDetailRow('אימייל', _userData!['email']),
                              _buildUserDetailRow('מזהה משתמש', _userData!['id']),
                              if (_userData!['phone_number'] != null)
                                _buildUserDetailRow('טלפון', _userData!['phone_number']),
                              if (_userData!['groups'] != null && _userData!['groups'] is List)
                                _buildUserDetailRow(
                                  'קבוצות',
                                  (_userData!['groups'] as List).join(', '),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _navigateToChat,
                            icon: const Icon(Icons.message),
                            label: const Text('שלח הודעה'),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
  
  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final url = Uri.parse('${AppConfig.baseUrl}${AppConfig.users}${widget.userId}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _userData = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = '❌ שגיאה בטעינת נתוני המשתמש (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = '❌ שגיאה: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildUserDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value ?? 'לא זמין',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          ownerId: _userData!['id'],
          currentUserId: currentUserId,
        ),
      ),
    );
  }

}
