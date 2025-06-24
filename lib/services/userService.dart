import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

final userProvider = FutureProvider<User>((ref) async {
  final prefs = await SharedPreferences.getInstance();

  // Try loading from cache first
  final cachedUserString = prefs.getString('user');
  if (cachedUserString != null && cachedUserString.isNotEmpty) {
    await saveTokenToServer(User.fromJson(json.decode(cachedUserString)).id);

    return User.fromJson(json.decode(cachedUserString));
  }

  // Load userId saved at login
  final userId = prefs.getString('userId');
  if (userId == null || userId.isEmpty) {
    throw Exception('No user ID found. User may not be logged in.');
  }

  // Fetch from API
  final response = await http.get(
    Uri.parse('${AppConfig.baseUrl}/users/$userId'),
  );

  if (response.statusCode == 200) {
    final user = User.fromJson(json.decode(response.body));
    await prefs.setString('user', json.encode(user.toJson()));
    await saveTokenToServer(user.id);

    return user;
  } else {
    throw Exception('Failed to load user');
  }
});
Future<List<Map<String, dynamic>>> searchGroupsByName(String query) async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getString('userId');

  final url = Uri.parse(
    '${AppConfig.baseUrl}/users/$userId/groups?search=$query',
  );
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final List data = json.decode(response.body);

    return data
        .cast<Map<String, dynamic>>()
        .where(
          (group) => group['name'].toString().toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
  } else {
    throw Exception('Failed to load groups');
  }
}

// Call this after user logs in
Future<void> saveTokenToServer(String userId) async {
  final token = await FirebaseMessaging.instance.getToken();
  print("FCM Token: $token");
  print("userId: $userId");

  if (token != null) {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/noti/save-token'), // Replace with your IP
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'fcmToken': token}),
    );

    if (response.statusCode == 200) {
      print("✅ Token saved to server");
    } else {
      print("❌ Failed to save token: ${response.body}");
    }
  }
}

Future<bool> createGroup(String name, String ownerId) async {
  final response = await http.post(
    Uri.parse('${AppConfig.baseUrl}/users/create_group'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'name': name, 'owner_id': ownerId}),
  );
  return response.statusCode == 200 || response.statusCode == 201;
}

Future<List<Map<String, dynamic>>> searchUsersByName(String query) async {
  final url = Uri.parse('${AppConfig.baseUrl}/users?search=$query');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final List data = json.decode(response.body);
    return data.cast<Map<String, dynamic>>();
  } else {
    throw Exception('Failed to search users');
  }
}

Future<bool> addUserToGroup(String groupId, String userId) async {
  final url = Uri.parse('${AppConfig.baseUrl}/users/$groupId/add-member');
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'user_id': userId}),
  );
  return response.statusCode == 200;
}


