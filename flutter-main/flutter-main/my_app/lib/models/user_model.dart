class UserModel {
  final String id;           // User UID or unique key
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isAdmin;

  UserModel({
    required this.id,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.isAdmin = false,
  });

  // Convert a Map (from Firebase) into a UserModel instance
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
      isAdmin: map['isAdmin'] ?? false,
    );
  }

  // Convert a UserModel instance into a Map (for Firebase)
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isAdmin': isAdmin,
    };
  }
}
