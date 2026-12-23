import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String userId;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
        userId: id,
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] ?? 'staff',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}