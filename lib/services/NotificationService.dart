import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import '../models/NotificationItem.dart'; // Adjust the import path

class NotificationService {
  static Future<List<NotificationItem>> fetchNotifications(String ownerId) async {
    final url = Uri.parse('${AppConfig.baseUrl}/noti/$ownerId'); // Replace with your IP and port
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => NotificationItem.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }
}
