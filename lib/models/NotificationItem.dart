class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String createdAt;
  final String? parkingPlaceId;  // optional
  final String? caughtBy;        // optional

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.parkingPlaceId,
    this.caughtBy,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      createdAt: json['created_at'],
      parkingPlaceId: json['parking_place_id'], // may be null
      caughtBy: json['caught_by'],               // may be null
    );
  }
}
