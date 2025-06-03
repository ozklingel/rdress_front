import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

final userProvider = FutureProvider<User>((ref) async {
  final prefs = await SharedPreferences.getInstance();

  // Try loading from cache first
  final cachedUserString = prefs.getString('user');
  if (cachedUserString != null && cachedUserString.isNotEmpty) {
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
    return user;
  } else {
    throw Exception('Failed to load user');
  }
});
