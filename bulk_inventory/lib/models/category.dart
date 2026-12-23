
import 'package:cloud_firestore/cloud_firestore.dart';

// InventoryCategory class represents a bulk inventory category.
class InventoryCategory {

  // Constructor is used to create an InventoryCategory object.
  const InventoryCategory({
    required this.id,
    required this.name,
    required this.numberOfBoxes,
    required this.amount,
    required this.createdAt,
  });

  // 'this' refers to the current object of the InventoryCategory class.
  // It assigns constructor parameter values to the corresponding class variables.

  // Stores the unique category document ID from Firestore.
  final String id;

  // Stores the name of the inventory category.
  final String name;

  // Stores the total number of boxes available in the category.
  final int numberOfBoxes;

  // Stores the price or amount associated with the category.
  final double amount;

  // Stores the category creation date and time.
  final DateTime createdAt;

  // Factory constructor converts a Firestore document into an InventoryCategory object.
  factory InventoryCategory.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc
  ) {

    // Retrieves document data from Firestore.
    // If no data exists, an empty map is used.
    final m = doc.data() ?? {};

    // Returns a new InventoryCategory object using Firestore data.
    return InventoryCategory(

      // Gets the document ID from Firestore.
      id: doc.id,

      // Gets the category name.
      // If missing, an empty string is assigned.
      name: m['name'] ?? '',

      // Gets the number of boxes.
      // Converts the numeric value into an integer.
      // If missing, the default value is 0.
      numberOfBoxes: (m['numberOfBoxes'] as num? ?? 0).toInt(),

      // Gets the category amount.
      // Converts the numeric value into a double.
      // If missing, the default value is 0.0.
      amount: (m['amount'] as num? ?? 0).toDouble(),

      // Converts Firestore Timestamp into Dart DateTime.
      // If missing, the current date and time are used.
      createdAt: (m['createdAt'] as Timestamp?)?.toDate()
          ?? DateTime.now(),
    );
  }

  // Converts an InventoryCategory object into a Map.
  // This format is used to store category information in Firestore.
  Map<String, dynamic> toMap() => {

    // Stores the category name.
    'name': name,

    // Stores the total number of boxes.
    'numberOfBoxes': numberOfBoxes,

    // Stores the category amount.
    'amount': amount,

    // Converts DateTime into Firestore Timestamp before saving.
    'createdAt': Timestamp.fromDate(createdAt),
  };
}