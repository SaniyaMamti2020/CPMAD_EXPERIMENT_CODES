// Imports Firebase Firestore to connect with the database.
import 'package:cloud_firestore/cloud_firestore.dart';

// Imports Firebase Authentication to manage user login and authentication.
import 'package:firebase_auth/firebase_auth.dart';

// Imports Riverpod to manage state and share data across the application.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports the AppUser model.
import '../models/app_user.dart';

// Imports the InventoryCategory model.
import '../models/category.dart';

// Imports the CustomerOrder model.
import '../models/order.dart';

// Imports the service class that handles Firestore operations.
import '../services/firestore_service.dart';


// Provider that gives access to the Firebase Authentication instance.
// It allows other parts of the app to use Firebase Auth.
final authProvider = Provider(
  (ref) => FirebaseAuth.instance,
);


// Provider that creates and provides the FirestoreService object.
// FirestoreService is responsible for reading and writing database data.
final firestoreProvider = Provider(
  (ref) => FirestoreService(FirebaseFirestore.instance),
);


// FutureProvider that fetches the currently logged-in user's profile.
final currentUserProvider = FutureProvider<AppUser>((ref) async {

  // Gets the currently logged-in Firebase user.
  final user = ref.watch(authProvider).currentUser;

  // Checks whether a user is logged in.
  // If no user is logged in, an exception is thrown.
  if (user == null) {
    throw Exception('Not signed in');
  }

  // Fetches the user's profile from Firestore using their unique UID.
  // Returns the profile as an AppUser object.
  return ref.watch(firestoreProvider).getUser(user.uid);
});


// StreamProvider that continuously listens for category changes in Firestore.
// It provides a list of InventoryCategory objects.
final categoriesProvider = StreamProvider<List<InventoryCategory>>(
  (ref) => ref.watch(firestoreProvider).watchCategories(),
);


// StreamProvider that continuously listens for order changes in Firestore.
// It provides a list of CustomerOrder objects.
final ordersProvider = StreamProvider<List<CustomerOrder>>(
  (ref) => ref.watch(firestoreProvider).watchOrders(),
);