import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerOrder {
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

  final String id, customerName, mobile, categoryId, categoryName;
  final int boxesPurchased;
  final double totalAmount, partialAmount, pendingAmount;
  final String paymentStatus, paymentType, description;
  final DateTime createdAt;

  double get collectedAmount => totalAmount - pendingAmount;

  factory CustomerOrder.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};

    return CustomerOrder(
      id: doc.id,
      customerName: m['customerName'] ?? '',
      mobile: m['mobile'] ?? '',
      categoryId: m['categoryId'] ?? '',
      categoryName: m['categoryName'] ?? '',
      boxesPurchased: (m['boxesPurchased'] as num? ?? 0).toInt(),
      totalAmount: (m['totalAmount'] as num? ?? 0).toDouble(),
      partialAmount: (m['partialAmount'] as num? ?? 0).toDouble(),
      pendingAmount: (m['pendingAmount'] as num? ?? 0).toDouble(),
      paymentStatus: m['paymentStatus'] ?? 'Pending',
      paymentType: m['paymentType'] ?? 'Cash',
      description: m['description'] ?? m['pendingDescription'] ?? '',
      createdAt:
          (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'customerName': customerName,
        'mobile': mobile,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'boxesPurchased': boxesPurchased,
        'totalAmount': totalAmount,
        'partialAmount': partialAmount,
        'pendingAmount': pendingAmount,
        'paymentStatus': paymentStatus,
        'paymentType': paymentType,
        'description': description,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}