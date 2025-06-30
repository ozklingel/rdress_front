import 'dart:io';

class ParkingPlace {
  final String id; // ← NEW
  final String address;
  final String owner;
  final String startTime;
  final String endTime;
  final bool isConnectedToElectricity;
  final double latitude;
  final double longitude;
  final String? groupId;
  final String? description;
  final File? imageFile; // Optional: used when uploading image from device
  final String? imageUrl; // Optional: used when retrieving image from backend

  ParkingPlace({
    required this.id, // ← NEW
    required this.address,
    required this.owner,
    required this.startTime,
    required this.endTime,
    required this.isConnectedToElectricity,
    required this.latitude,
    required this.longitude,
    this.groupId,
    this.description,
    this.imageFile,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id, // ← NEW
      'address': address,
      'owner': owner,
      'start_time': startTime,
      'end_time': endTime,
      'is_connected_to_electricity': isConnectedToElectricity,
      'latitude': latitude,
      'longitude': longitude,
      'group_id': groupId,
      'description': description,
      'image_url': imageUrl, // Only include URL, not file
    };
  }

  factory ParkingPlace.fromJson(Map<String, dynamic> json) {
    return ParkingPlace(
      id: json['id'], // ← NEW
      address: json['address'],
      owner: json['owner'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      isConnectedToElectricity: json['is_connected_to_electricity'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      groupId: json['group_id'],
      description: json['description'],
      imageUrl: json['image_url'],
    );
  }
}
