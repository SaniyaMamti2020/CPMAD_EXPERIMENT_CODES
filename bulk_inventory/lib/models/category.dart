import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryCategory {
  const InventoryCategory({
    required this.id,
    required this.name,
    required this.numberOfBoxes,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int numberOfBoxes;
  final double amount;
  final DateTime createdAt;

  factory InventoryCategory.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final m = doc.data() ?? {};

    return InventoryCategory(
      id: doc.id,
      name: m['name'] ?? '',
      numberOfBoxes: (m['numberOfBoxes'] as num? ?? 0).toInt(),
      amount: (m['amount'] as num? ?? 0).toDouble(),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'numberOfBoxes': numberOfBoxes,
        'amount': amount,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}