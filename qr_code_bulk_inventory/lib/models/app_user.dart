// Import Firebase Firestore to use the Timestamp data type.
import 'package:cloud_firestore/cloud_firestore.dart';

// AppUser class represents a user in the Bulk Inventory project.
class AppUser {
  
  // Constructor is used to create an AppUser object.
  const AppUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  // 'this' refers to the current object of the AppUser class.
  // It assigns constructor parameter values to the corresponding class variables.
  
  // Stores the unique Firebase user ID.
  final String userId;

  // Stores the user's name.
  final String name;

  // Stores the user's email address.
  final String email;

  // Stores the user's role (Admin or Staff).
  final String role;

  // Stores the date and time when the user profile was created.
  final DateTime createdAt;

  // Factory constructor converts Firestore document data into an AppUser object.
  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
    
    // Assigns the Firestore document ID as the user ID.
    userId: id,

    // Gets the user's name from Firestore.
    // If the name is missing, an empty string is assigned.
    name: map['name'] ?? '',

    // Gets the user's email from Firestore.
    // If the email is missing, an empty string is assigned.
    email: map['email'] ?? '',

    // Gets the user's role from Firestore.
    // If the role is missing, the default role is staff.
    role: map['role'] ?? 'staff',

    // Converts Firestore Timestamp into Dart DateTime.
    // If the timestamp is missing, the current date and time are used.
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}