class ParkingPlace {
  final String address;
  final String owner;
  final String startTime;
  final String endTime;
  final bool isConnectedToElectricity;
  final double latitude;
  final double longitude;
  final String? groupId; // ← new optional field

  ParkingPlace({
    required this.address,
    required this.owner,
    required this.startTime,
    required this.endTime,
    required this.isConnectedToElectricity,
    required this.latitude,
    required this.longitude,
    this.groupId,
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
      if (groupId != null) 'group_id': groupId, // ← include if not null
    };
  }

  factory ParkingPlace.fromJson(Map<String, dynamic> json) {
    return ParkingPlace(
      address: json['address'] as String,
      owner: json['owner'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      isConnectedToElectricity: json['is_connected_to_electricity'] as bool,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      groupId: json['group_id'], // ← nullable, no casting
    );
  }
}
