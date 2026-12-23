// Imports Cloud Firestore classes like DocumentSnapshot and Timestamp.
import 'package:cloud_firestore/cloud_firestore.dart';

// Model class representing a customer's order.
class CustomerOrder {

  // Constructor used to create a CustomerOrder object.
  // 'const' allows compile-time constant objects when possible.
  CustomerOrder({
    required this.id,
    required this.customerName,
    required this.mobile,
    required this.categoryId,
    required this.categoryName,
    required this.boxesPurchased,
    required this.totalAmount,
    required this.partialAmount,
    required this.pendingAmount,
    required this.paymentStatus,
    required this.paymentType,
    required this.description,
    required this.createdAt,
  });

  // 'this' refers to the current object's instance variables.
  // 'required' means these values must be provided when creating an object.

  // final variables can only be assigned once.
  final String id, customerName, mobile, categoryId, categoryName;

  // Stores the number of boxes purchased.
  final int boxesPurchased;

  // Stores the total, partially paid, and pending amounts.
  final double totalAmount, partialAmount, pendingAmount;

  // Stores payment details and order description.
  final String paymentStatus, paymentType, description;

  // Stores the date and time when the order was created.
  final DateTime createdAt;

  // Getter that calculates how much money has been collected.
  // It subtracts the pending amount from the total amount.
  double get collectedAmount => totalAmount - pendingAmount;

  // Factory constructor converts a Firestore document into a CustomerOrder object.
  factory CustomerOrder.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {

    // Gets all document fields as a Map.
    // If the document has no data, an empty Map is used.
    final m = doc.data() ?? {};

    // Creates and returns a CustomerOrder object using Firestore data.
    return CustomerOrder(
      // Firestore document ID.
      id: doc.id,

      // Reads customer details. Uses an empty string if data is missing.
      customerName: m['customerName'] ?? '',
      mobile: m['mobile'] ?? '',

      // Reads the category details.
      categoryId: m['categoryId'] ?? '',
      categoryName: m['categoryName'] ?? '',

      // Reads the number of boxes.
      // 'num' handles both integer and decimal numeric values.
      // toInt() converts the value into an integer.
      boxesPurchased: (m['boxesPurchased'] as num? ?? 0).toInt(),

      // Reads the payment amounts.
      // toDouble() converts numeric values into double values.
      totalAmount: (m['totalAmount'] as num? ?? 0).toDouble(),
      partialAmount: (m['partialAmount'] as num? ?? 0).toDouble(),
      pendingAmount: (m['pendingAmount'] as num? ?? 0).toDouble(),

      // Reads payment status and type.
      // Uses default values if the fields are missing.
      paymentStatus: m['paymentStatus'] ?? 'Pending',
      paymentType: m['paymentType'] ?? 'Cash',

      // Reads the description.
      // If 'description' is missing, it checks 'pendingDescription'.
      description: m['description'] ?? m['pendingDescription'] ?? '',

      // Converts Firestore Timestamp into Dart DateTime.
      // Uses the current date and time if the timestamp is missing.
      createdAt:
          (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Converts a CustomerOrder object into a Map.
  // This Map can be stored in a Firestore document.
  Map<String, dynamic> toMap() => {

    // Stores customer details.
    'customerName': customerName,
    'mobile': mobile,

    // Stores category details.
    'categoryId': categoryId,
    'categoryName': categoryName,

    // Stores the purchased quantity.
    'boxesPurchased': boxesPurchased,

    // Stores payment amounts.
    'totalAmount': totalAmount,
    'partialAmount': partialAmount,
    'pendingAmount': pendingAmount,

    // Stores payment information.
    'paymentStatus': paymentStatus,
    'paymentType': paymentType,

    // Stores the order description.
    'description': description,

    // Converts Dart DateTime into Firestore Timestamp.
    'createdAt': Timestamp.fromDate(createdAt),
  };
}