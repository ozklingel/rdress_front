// lib/constants.dart
class AppConfig {
  static const String baseUrl = 'http://54.155.45.119:5000';
  //static const String baseUrl = 'http://192.168.66.113:5000';
  //static const String baseUrl = 'http://127.0.0.1:5000';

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
