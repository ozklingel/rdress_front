
// lib/models/parking_place.dart
class ParkingPlace {
  final String id;
  final String address;
  final String owner;
  final String timePeriod;
  final bool isConnectedToElectricity;
  final double latitude;
  final double longitude;

  ParkingPlace({
    required this.id,
    required this.address,
    required this.owner,
    required this.timePeriod,
    required this.isConnectedToElectricity,
    required this.latitude,
    required this.longitude,
  });

  factory ParkingPlace.fromJson(Map<String, dynamic> json) {
    return ParkingPlace(
      id: json['id'],
      address: json['address'],
      owner: json['owner'],
      timePeriod: json['time_period'],
      isConnectedToElectricity: json['is_connected_to_electricity'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}
