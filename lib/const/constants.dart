// lib/constants.dart
class AppConfig {
//static const String baseUrl = 'https://parkit.zapto.org';
  //static const String baseUrl = 'http://10.100.102.14:5000';
  //static const String baseUrl = 'https://parkit-back-1.onrender.com';
  static const String baseUrl = 'http://10.0.2.2:1010/';

//static const String baseUrl = 'http://localhost:1010/';

  static var searchByCoordinatot = '/parking_place/searchByCoordinatot';

  static var parking_place_by_user = '/parking_place/by_user/';

  static var parking_place = '/parking_place/';

  static var parking_place_create = '/parking_place/create';

  static var parking_place_google_map_autocomplete =
      '/parking_place/google_map/autocomplete?input=';

  static var parking_place_google_map_details =
      '/parking_place/google_map/details?place_id=';

  static var users = '/users/';

  static var users_serach = '/users/?search=';

  static var users_create_group = '/users/create_group';

  static var users_groups = '/users/groups';

  static var join = '/join';

  static var addMember = '/add-member';
}
