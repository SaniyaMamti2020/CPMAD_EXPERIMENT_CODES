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
  CollectionReference<Map<String, dynamic>> get boxes => db.collection('Boxes');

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

  /// Records one intentional, successful QR scan independently of order creation.
  /// This lets reports count scans even when the user later cancels the order.
  Future<void> recordBoxScan(String boxId) async {
    final boxRef = boxes.doc(boxId);
    final scanRef = db.collection('BoxScans').doc();
    await db.runTransaction((transaction) async {
      final snapshot = await transaction.get(boxRef);
      if (!snapshot.exists) {
        throw StateError('Scanned box does not exist.');
      }
      transaction.update(boxRef, {
        'scanCount': FieldValue.increment(1),
        'lastScannedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(scanRef, {
        'boxId': boxId,
        'boxCode': snapshot.data()?['boxCode'] ?? '',
        'categoryId': snapshot.data()?['categoryId'] ?? '',
        'scannedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> saveOrder({
    String? id, required String customerName, required String mobile,
    required InventoryCategory category, required int boxes,
    required double total, required double paid, required String paymentType,
    required String description, required List<CustomerOrder> existingOrders,
    String? boxId, String? boxCode,
  }) async {
    if (customerName.trim().isEmpty) throw ArgumentError('Customer name is required.');
    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) throw ArgumentError('Enter a valid 10-digit mobile number.');
    if (boxes <= 0 || total <= 0 || paid < 0 || paid > total) throw ArgumentError('Check boxes and payment amounts.');
    final alreadyUsed = existingOrders.where((o) => o.categoryId == category.id && o.id != id).fold<int>(0, (total, o) => total + o.boxesPurchased);
    // Bulk/manual orders consume category stock. A scanned QR identifies a
    // reusable box and must be allowed to create multiple linked orders.
    if (boxId == null && boxes + alreadyUsed > category.numberOfBoxes) {
      throw ArgumentError('Not enough boxes available in this category.');
    }

    final pending = total - paid;
    final status = pending == 0 ? 'Paid' : (paid == 0 ? 'Pending' : 'Partial Paid');
    final orderRef = id == null ? orders.doc() : orders.doc(id);
    final orderData = {
      'customerName': customerName.trim(), 'mobile': mobile,
      'categoryId': category.id, 'categoryName': category.name,
      'boxesPurchased': boxes, 'totalAmount': total,
      'partialAmount': paid, 'pendingAmount': pending,
      'paymentStatus': status, 'paymentType': paymentType,
      'description': description.trim(), 'pendingDescription': description.trim(),
      'boxId': boxId, 'boxCode': boxCode,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (boxId != null) {
      if (boxes != 1) throw ArgumentError('A scanned QR code represents exactly one box.');
      final boxRef = this.boxes.doc(boxId);
      await db.runTransaction((transaction) async {
        final boxSnapshot = await transaction.get(boxRef);
        if (!boxSnapshot.exists) throw StateError('Scanned box does not exist.');
        final boxData = boxSnapshot.data()!;
        if (boxData['categoryId'] != category.id) throw StateError('Scanned box category mismatch.');
        // A QR label identifies a reusable physical box, not a one-time ticket.
        // Every successful scan/order creates a separate order linked to this box.
        transaction.set(orderRef, orderData);
        transaction.update(boxRef, {
          'status': 'Available',
          'lastOrderId': orderRef.id,
        });
      });
    } else {
      await orderRef.set(orderData);
    }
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


  /// Creates any missing box records for a category.
  /// Existing box records are retained, so tapping this twice won't duplicate them.
  Future<int> generateMissingBoxes(InventoryCategory category) async {
    final existing = await boxes
        .where('categoryId', isEqualTo: category.id)
        .get();

    final missing = category.numberOfBoxes - existing.docs.length;
    if (missing <= 0) return 0;

    // Continue after the highest existing suffix, even if a box was deleted.
    var highestSequence = 0;
    for (final doc in existing.docs) {
      final code = (doc.data()['boxCode'] ?? '').toString();
      final suffix = int.tryParse(code.split('-').last) ?? 0;
      if (suffix > highestSequence) highestSequence = suffix;
    }
    var created = 0;

    // Firestore batches support at most 500 writes. Use 450 for headroom.
    while (created < missing) {
      final batch = db.batch();
      final chunkSize = (missing - created) > 450 ? 450 : missing - created;

      for (var i = 0; i < chunkSize; i++) {
        final sequence = highestSequence + created + i + 1;
        final doc = boxes.doc(); // Firestore-generated unique document ID.
        batch.set(doc, {
          'boxCode': 'BOX-${category.id.substring(0, category.id.length < 6 ? category.id.length : 6).toUpperCase()}-${sequence.toString().padLeft(4, '0')}',
          'categoryId': category.id,
          'categoryName': category.name,
          'status': 'Available',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      created += chunkSize;
    }

    return created;
  }

  Stream<List<Map<String, dynamic>>> watchBoxes() => boxes
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList());

  /// Live order history for one reusable box. Each scan-created order is retained.
  Stream<List<Map<String, dynamic>>> watchOrdersForBox(String boxId) => orders
      .where('boxId', isEqualTo: boxId)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList());

  Future<Map<String, dynamic>?> getBox(String id) async {
    final doc = await boxes.doc(id).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  Future<void> deleteCategory(String id) => categories.doc(id).delete();
}
