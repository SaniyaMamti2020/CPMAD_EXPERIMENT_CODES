// Imports Firebase Authentication for user login.
import 'package:firebase_auth/firebase_auth.dart';

// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports authProvider to access Firebase Authentication.
import '../providers/providers.dart';


// LoginScreen displays the login interface.
// ConsumerStatefulWidget supports Riverpod and changing local state.
class LoginScreen extends ConsumerStatefulWidget {

  // Constructor of LoginScreen.
  const LoginScreen({super.key});

  // Creates the state object for LoginScreen.
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}


// State class manages login-related variables and UI.
class _LoginScreenState extends ConsumerState<LoginScreen> {

  // Controllers read the email and password entered by the user.
  final email = TextEditingController();
  final password = TextEditingController();

  // Indicates whether the login process is running.
  // Initially false because login has not started.
  bool busy = false;

  // Stores an error message if login fails.
  // '?' means this variable can also contain null.
  String? error;


  // dispose() releases resources when the screen is removed.
  @override
  void dispose() {

    // Releases the email controller.
    email.dispose();

    // Releases the password controller.
    password.dispose();

    // Calls the parent class dispose method.
    super.dispose();
  }


  // Asynchronous function that handles user login.
  Future<void> login() async {

    // Checks whether the email contains '@'
    // and whether the password field is empty.
    if (!email.text.contains('@') || password.text.isEmpty) {

      // Updates the error message and rebuilds the UI.
      setState(() => error = 'Enter a valid email and password.');

      // Stops the login function if validation fails.
      return;
    }

    // Updates the UI before starting authentication.
    setState(() {
      busy = true;  // Enables loading state.
      error = null; // Clears any previous error message.
    });

    try {

      // Reads authProvider to access Firebase Authentication.
      // Calls Firebase email and password sign-in method.
      await ref.read(authProvider).signInWithEmailAndPassword(

        // Sends the trimmed email to Firebase.
        // trim() removes unnecessary spaces at the beginning and end.
        email: email.text.trim(),

        // Sends the entered password to Firebase.
        password: password.text,
      );

    }

    // Handles errors specifically related to Firebase Authentication.
    on FirebaseAuthException catch (e) {

      // Displays the Firebase error message.
      // If no message exists, displays the default message.
      setState(() {
        error = e.message ?? 'Unable to sign in.';
      });

    }

    // Handles other unexpected errors.
    catch (e) {

      // Converts the error into text and displays it.
      setState(() {
        error = e.toString();
      });

    }

    // finally always executes whether login succeeds or fails.
    finally {

      // Checks whether this screen is still active.
      if (mounted) {

        // Stops the loading state.
        setState(() => busy = false);
      }
    }
  }


  // build() creates the login screen UI.
  @override
  Widget build(BuildContext context) => Scaffold(

    // Center places the login card in the middle of the screen.
    body: Center(

      // Restricts the maximum width of the login interface.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),

        // Card gives the login interface a card-like appearance.
        child: Card(

          // Adds space inside the card.
          child: Padding(
            padding: const EdgeInsets.all(28),

            // Column arranges all login elements vertically.
            child: Column(
              mainAxisSize: MainAxisSize.min,

              // Makes children stretch across the available width.
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [

                // Inventory icon displayed at the top.
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 48,
                ),

                // Adds vertical spacing.
                const SizedBox(height: 12),

                // Displays the application name.
                Text(
                  'Bulk Inventory',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                // Email input field.
                TextField(
                  controller: email,

                  // Opens an email-friendly keyboard.
                  keyboardType: TextInputType.emailAddress,

                  decoration: const InputDecoration(
                    labelText: 'Email',

                    // Email icon inside the input field.
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 12),

                // Password input field.
                TextField(
                  controller: password,

                  // Hides password characters while typing.
                  obscureText: true,

                  decoration: const InputDecoration(
                    labelText: 'Password',

                    // Lock icon inside the password field.
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),

                // Displays an error message only when error is not null.
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),

                    child: Text(
                      error!,

                      // Displays error text in red.
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                const SizedBox(height: 20),

                // Sign-in button.
                FilledButton(

                  // Disables the button while login is in progress.
                  onPressed: busy ? null : login,

                  // Shows a loading indicator when busy is true.
                  // Otherwise, displays the Sign in text.
                  child: busy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}