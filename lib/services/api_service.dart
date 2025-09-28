import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import '../models/user.dart';
import '../models/clothing_item.dart';

class ApiService {
//static const String baseUrl = 'http://10.100.102.6:1010/';
//static const String baseUrl = 'http://localhost:1010/';//web

  // Register// services/api_service.dart
static Future<User?> register(String username, String password) async {
  final response = await http.post(
    Uri.parse('${AppConfig.baseUrl}/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'username': username, 'password': password}),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return User(
      id: data['id'], // make sure backend returns the new user's id
      username: data['username'],
    );
  }
  return null;
}
static Future<String> getRequest(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception('GET request failed with status: ${response.statusCode}');
    }
  }

  // Login
  static Future<User?> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return User(id: data['user_id'], username: username,);
    }
    return null;
  }

  // Upload clothing item
  static Future<bool> uploadClothingItem(String? userId, String category, File file) async {
    var request = http.MultipartRequest('POST', Uri.parse('${AppConfig.baseUrl}/items/upload'));
    request.fields['user_id'] = userId.toString();
    request.fields['category'] = category;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final response = await request.send();
    return response.statusCode == 200;
  }

  // Get items by category
  static Future<List<ClothingItem>> getItems(String? userId, [String? category]) async {
    var url = '${AppConfig.baseUrl}/items?user_id=$userId';
    if (category != null) url += '&category=$category';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List jsonData = jsonDecode(response.body);
      return jsonData.map((item) => ClothingItem.fromJson(item)).toList();
    }
    return [];
  }


  static Future<String> httpGet(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception('GET request failed with status: ${response.statusCode}');
    }
  }
}
