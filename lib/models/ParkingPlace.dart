class ParkingPlace {
  final String address;
  final String owner;
  final String startTime;
  final String endTime;
  final bool isConnectedToElectricity;
  final double latitude;
  final double longitude;

  ParkingPlace({
    required this.address,
    required this.owner,
    required this.startTime,
    required this.endTime,
    required this.isConnectedToElectricity,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'owner': owner,
      'start_time': startTime,
      'end_time': endTime,
      'is_connected_to_electricity': isConnectedToElectricity,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
