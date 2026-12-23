// Imports Flutter widgets such as Scaffold, Center, Text, and buttons.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports providers used to access Firebase Authentication and user profile.
import '../providers/providers.dart';

// Imports the login screen shown when the user is not logged in.
import 'login_screen.dart';

// Imports the home screen shown after successful authentication.
import 'home_screen.dart';


// AuthGate decides which screen should be displayed based on login status.
// ConsumerWidget allows this widget to access Riverpod providers.
class AuthGate extends ConsumerWidget {

  // Constructor of AuthGate.
  // super.key passes the widget key to the parent class.
  const AuthGate({super.key});

  // build() creates the user interface.
  // context provides information about the widget's location in the widget tree.
  // ref is used to access Riverpod providers.
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Gets the Firebase Authentication instance from authProvider.
    final auth = ref.watch(authProvider);

    // StreamBuilder listens continuously to authentication state changes.
    return StreamBuilder(
      // This stream detects login and logout changes.
      stream: auth.authStateChanges(),

      // This function rebuilds the UI whenever the stream sends new data.
      builder: (context, snapshot) {

        // Checks whether Firebase is still checking the login status.
        if (snapshot.connectionState == ConnectionState.waiting) {

          // Displays a loading indicator while checking authentication.
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If no authenticated user exists, show the LoginScreen.
        if (snapshot.data == null) {
          return const LoginScreen();
        }

        // If the user is logged in, fetch their profile from Firestore.
        final profile = ref.watch(currentUserProvider);

        // .when() handles the three possible FutureProvider states:
        // loading, error, and data.
        return profile.when(

          // Displays a loading indicator while fetching the user profile.
          loading: () => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),

          // Runs when fetching the user profile fails.
          error: (e, _) => Scaffold(
            body: Center(
              child: Padding(
                // Adds 24 pixels of space around the content.
                padding: const EdgeInsets.all(24),

                child: Column(
                  // Keeps the column as small as its children require.
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    // Displays the profile error message.
                    // $e inserts the actual error into the text.
                    Text(
                      'Account profile error\n$e',
                      textAlign: TextAlign.center,
                    ),

                    // Adds vertical spacing of 16 pixels.
                    const SizedBox(height: 16),

                    // Button that signs the user out of Firebase.
                    FilledButton(
                      onPressed: () => auth.signOut(),

                      // Text displayed inside the button.
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Runs when the user profile is successfully fetched.
          // Passes the user object to the HomeScreen.
          data: (user) => HomeScreen(user: user),
        );
      },
    );
  }
}