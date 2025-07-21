import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';

class OwnerService {
  static Future<String?> fetchPhoneNumber(String ownerId) async {
    final Uri url = Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$ownerId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['phone_number'] as String?;
      } else {
        print('Failed to fetch owner: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching owner: $e');
      return null;
    }
  }

  static Future<String?> fetchOwnerName(String ownerId) async {
    final Uri url = Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$ownerId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['username'] as String?;
      } else {
        print('Failed to fetch owner: ${response.statusCode}, $ownerId');
        return null;
      }
    } catch (e) {
      print('Error fetching owner: $e');
      return null;
    }
  }

  static Future<bool> sendNotificationToOwner(
    String ownerId,
    userId,
    parkingPlaceId,
  ) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/noti/send-notification'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'owner_id': ownerId,
        "parking_place_id": parkingPlaceId,
        "caught_by": userId,
      }),
    );

    print(response.statusCode);
    return response.statusCode == 200;
  }
}
