class User {
  final String id;
  final String username;

  User({required this.id, required this.username});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'] ?? '', username: json['username'] ?? 'User');
  }

  Map<String, dynamic> toJson() => {'id': id, 'username': username};

  @override
  String toString() => 'User(id: $id, username: $username)';
}
