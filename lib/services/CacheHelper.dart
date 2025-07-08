import 'package:hive/hive.dart';

class CacheHelper {
  static Box get box => Hive.box('cache');

  static Future<void> saveUser(String userId, String userJson) async {
    await box.put('userId', userId);
    await box.put('user', userJson);
  }

  static String? getUserJson() => box.get('user');

  static String? getUserId() => box.get('userId');

  static Future<void> clearCache() async {
    await box.clear();
  }
}
