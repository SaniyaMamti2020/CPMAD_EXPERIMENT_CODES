import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../models/category.dart';
import '../models/order.dart';
import '../services/firestore_service.dart';

final authProvider = Provider(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider(
  (ref) => FirestoreService(FirebaseFirestore.instance),
);

final currentUserProvider = FutureProvider<AppUser>((ref) async {
  final user = ref.watch(authProvider).currentUser;
  if (user == null) {
    throw Exception('Not signed in');
  }

  return ref.watch(firestoreProvider).getUser(user.uid);
});

final categoriesProvider = StreamProvider<List<InventoryCategory>>(
  (ref) => ref.watch(firestoreProvider).watchCategories(),
);

final ordersProvider = StreamProvider<List<CustomerOrder>>(
  (ref) => ref.watch(firestoreProvider).watchOrders(),
);

final boxesProvider = StreamProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(firestoreProvider).watchBoxes(),
);
