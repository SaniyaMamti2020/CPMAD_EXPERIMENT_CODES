import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/category.dart';
import '../models/order.dart';

class FirestoreService {
  FirestoreService(this.db);
  final FirebaseFirestore db;

  CollectionReference<Map<String, dynamic>> get users => db.collection('users');
  CollectionReference<Map<String, dynamic>> get categories => db.collection('Categories');
  CollectionReference<Map<String, dynamic>> get orders => db.collection('Orders');

  Future<AppUser> getUser(String uid) async {
    final snap = await users.doc(uid).get();
    if (!snap.exists) throw Exception('No user profile exists. Ask an admin to provision this account.');
    return AppUser.fromMap(uid, snap.data()!);
  }

  Stream<List<InventoryCategory>> watchCategories() => categories
      .orderBy('createdAt', descending: true).snapshots()
      .map((s) => s.docs.map(InventoryCategory.fromDoc).toList());

  Stream<List<CustomerOrder>> watchOrders() => orders
      .orderBy('createdAt', descending: true).snapshots()
      .map((s) => s.docs.map(CustomerOrder.fromDoc).toList());

  Future<void> addCategory(String name, int boxes, double amount) async {
    if (name.trim().isEmpty || boxes <= 0 || amount < 0) {
      throw ArgumentError('Enter a category name, positive box count, and valid amount.');
    }
    await categories.add({
      'name': name.trim(), 'numberOfBoxes': boxes, 'amount': amount,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveOrder({
    String? id, required String customerName, required String mobile,
    required InventoryCategory category, required int boxes,
    required double total, required double paid, required String paymentType,
    required String description, required List<CustomerOrder> existingOrders,
  }) async {
    if (customerName.trim().isEmpty) throw ArgumentError('Customer name is required.');
    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) throw ArgumentError('Enter a valid 10-digit mobile number.');
    if (boxes <= 0 || total <= 0 || paid < 0 || paid > total) throw ArgumentError('Check boxes and payment amounts.');
    final alreadyUsed = existingOrders.where((o) => o.categoryId == category.id && o.id != id).fold<int>(0, (total, o) => total + o.boxesPurchased);
    if (boxes + alreadyUsed > category.numberOfBoxes) throw ArgumentError('Not enough boxes available in this category.');

    final pending = total - paid;
    final status = pending == 0 ? 'Paid' : (paid == 0 ? 'Pending' : 'Partial Paid');
    final ref = id == null ? orders.doc() : orders.doc(id);
    await ref.set({
      'customerName': customerName.trim(), 'mobile': mobile,
      'categoryId': category.id, 'categoryName': category.name,
      'boxesPurchased': boxes, 'totalAmount': total,
      'partialAmount': paid, 'pendingAmount': pending,
      'paymentStatus': status, 'paymentType': paymentType,
      'description': description.trim(), 'pendingDescription': description.trim(),
      'createdAt': id == null ? FieldValue.serverTimestamp() : FieldValue.serverTimestamp(),
    });
  }

  Future<void> recordPayment(CustomerOrder order, double newCollected,
      String paymentType, String description) async {
    if (newCollected < 0 || newCollected > order.totalAmount) {
      throw ArgumentError('Collected amount must be between ₹0 and the order total.');
    }
    final pending = order.totalAmount - newCollected;
    final status = pending == 0 ? 'Paid' : (newCollected == 0 ? 'Pending' : 'Partial Paid');
    await orders.doc(order.id).update({
      'partialAmount': newCollected, 'pendingAmount': pending,
      'paymentStatus': status, 'paymentType': paymentType,
      'description': description.trim(), 'pendingDescription': description.trim(),
    });
  }

  Future<void> deleteCategory(String id) => categories.doc(id).delete();
}
