// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports Firebase Core to initialize Firebase.
import 'package:firebase_core/firebase_core.dart';

// Imports Firebase configuration generated for different platforms.
import 'firebase_options.dart';

// Imports the authentication gateway screen.
import 'screens/auth_gate.dart';


// Main function: execution starts from here.
void main() async {

  // Ensures Flutter engine is initialized before using plugins.
  // Required because Firebase initialization is performed before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Initializes Firebase for the current platform.
  await Firebase.initializeApp(

    // Loads the correct Firebase configuration
    // for Android, Windows, iOS, web, etc.
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Starts the Flutter application.
  runApp(

    // ProviderScope enables Riverpod providers throughout the application.
    const ProviderScope(

      // Sets BulkInventoryApp as the root widget.
      child: BulkInventoryApp(),
    ),
  );
}


// Root widget of the Bulk Inventory application.
class BulkInventoryApp extends StatelessWidget {

  // Constructor of the application widget.
  const BulkInventoryApp({super.key});


  // Builds the application UI.
  @override
  Widget build(BuildContext context) {

    // MaterialApp provides the basic structure and configuration
    // for a Material Design Flutter application.
    return MaterialApp(

      // Application name.
      title: 'Bulk Inventory',

      // Hides the debug banner from the top-right corner.
      debugShowCheckedModeBanner: false,


      // Defines the application's overall theme.
      theme: ThemeData(

        // Enables Material Design 3 components and styling.
        useMaterial3: true,

        // Generates the app's colour scheme using this seed colour.
        colorSchemeSeed: const Color(0xFF315C9B),

        // Sets the default background colour of Scaffold widgets.
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),


        // Defines the default appearance of input fields.
        inputDecorationTheme: const InputDecorationTheme(

          // Gives input fields an outlined border.
          border: OutlineInputBorder(),

          // Enables a background fill inside input fields.
          filled: true,

          // Sets input field background colour to white.
          fillColor: Colors.white,
        ),


        // Defines the default appearance of Card widgets.
        cardTheme: CardThemeData(

          // Removes the card's elevation or shadow.
          elevation: 0,

          // Sets card background colour to white.
          color: Colors.white,

          // Gives cards rounded corners.
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),


      // Sets AuthGate as the first screen displayed by the application.
      // AuthGate decides whether to show LoginScreen or HomeScreen.
      home: const AuthGate(),
    );
  }
}