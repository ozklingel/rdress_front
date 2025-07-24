import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/const/constants.dart';
import '../models/user.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

final userProvider = FutureProvider<User>((ref) async {
  print('[UserProvider] Checking cache for user data');

  final cachedUserJson = CacheHelper.getUserJson();
  if (cachedUserJson != null && cachedUserJson.isNotEmpty) {
    print('[UserProvider] Found cached user data, decoding...');
    final cachedUser = User.fromJson(json.decode(cachedUserJson));
    print('[UserProvider] Cached user id: ${cachedUser.id}');
    await saveTokenToServer(cachedUser.id);
    print('[UserProvider] Token saved to server for cached user');
    return cachedUser;
  }

  final userId = CacheHelper.getUserId();
  print('[UserProvider] No cached user data found, checking userId: $userId');

  if (userId == null || userId.isEmpty) {
    print('[UserProvider] No userId found in cache. User not logged in.');
    throw Exception('No user ID found. User may not be logged in.');
  }

  print('[UserProvider] Fetching user data from API for userId=$userId');
  final response = await http.get(
    Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$userId'),
  );

  print('[UserProvider] API response status: ${response.statusCode}');

  if (response.statusCode == 200) {
    final user = User.fromJson(json.decode(response.body));
    print(
      '[UserProvider] User data fetched successfully. Caching user id: ${user.id}',
    );
    await CacheHelper.saveUser(user.id, json.encode(user.toJson()));
    await saveTokenToServer(user.id);
    print('[UserProvider] User cached and token saved to server');
    return user;
  } else {
    print('[UserProvider] Failed to load user from API');
    throw Exception('Failed to load user');
  }
});

Future<List<Map<String, dynamic>>> searchGroupsByName(String query) async {
  final userId = CacheHelper.getUserId();

  final url = Uri.parse(
    '${AppConfig.baseUrl}${AppConfig.users}/groups/$userId?search=$query',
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
    Uri.parse('${AppConfig.baseUrl}${AppConfig.users_create_group}'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'name': name, 'owner_id': ownerId}),
  );
  return response.statusCode == 200 || response.statusCode == 201;
}

Future<List<Map<String, dynamic>>> searchUsersByName(String query) async {
  final url = Uri.parse('${AppConfig.baseUrl}${AppConfig.users_serach}$query');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    print(response.body);
    final List data = json.decode(response.body);
    return data.cast<Map<String, dynamic>>();
  } else {
    throw Exception('Failed to search users');
  }
}

Future<void> addUserToGroup(String groupId, String askerId, context) async {
  final url = Uri.parse(
    '${AppConfig.baseUrl}/users/$groupId${AppConfig.addMember}',
  );
  var userId = CacheHelper.getUserId()!;

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'asker_id': askerId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('✅ Success: ${data['message']}');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('משתמש נוסף בהצלחה')));
    } else {
      print('❌ Error ${response.statusCode}: ${response.body}');
    }
  } catch (e) {
    print('❗ Exception occurred: $e');
  }
}

