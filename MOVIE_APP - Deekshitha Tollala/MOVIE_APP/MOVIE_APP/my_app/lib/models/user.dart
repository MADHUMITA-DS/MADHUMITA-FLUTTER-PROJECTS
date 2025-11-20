class User {
  final String id;
  final String email;
  final String name;
  final DateTime joinDate;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.joinDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'joinDate': joinDate.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      joinDate: DateTime.parse(json['joinDate']),
    );
  }
}