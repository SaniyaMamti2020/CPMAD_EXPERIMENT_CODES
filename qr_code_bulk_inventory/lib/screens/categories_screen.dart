// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports the AppUser model to access logged-in user details.
import '../models/app_user.dart';

// Imports providers to access Firestore and category data.
import '../providers/providers.dart';

// Imports the money formatting function.
import '../utils/format.dart';


// CategoriesScreen displays all available bulk inventory categories.
// ConsumerWidget allows this screen to access Riverpod providers.
class CategoriesScreen extends ConsumerWidget {

  // Constructor receives the logged-in user's details.
  const CategoriesScreen({super.key, required this.user});

  // Stores the currently logged-in user's information.
  final AppUser user;


  // Function to add a new category.
  // It is asynchronous because it opens a dialog and saves data to Firestore.
  // context is used for navigation and displaying messages.
  // ref is used to access Riverpod providers.
  Future<void> _add(BuildContext context, WidgetRef ref) async {

    // Creates controllers to read text entered into the input fields.
    final name = TextEditingController();
    final boxes = TextEditingController();
    final amount = TextEditingController();

    // Creates a form key to validate all form fields.
    final form = GlobalKey<FormState>();

    // Opens a dialog and waits for the user's response.
    // Returns true when Save is pressed after successful validation.
    // Returns false when Cancel is pressed.
    final result = await showDialog<bool>(
      context: context,

      // Builds the alert dialog.
      builder: (ctx) => AlertDialog(

        // Dialog heading.
        title: const Text('Add bulk category'),

        // Form contains all input fields.
        content: Form(
          key: form,

          // Column arranges input fields vertically.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Input field for category name.
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Category name',
                ),

                // Checks whether the category name is empty.
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Required'
                        : null,
              ),

              // Adds vertical spacing between fields.
              const SizedBox(height: 10),

              // Input field for the number of boxes.
              TextFormField(
                controller: boxes,

                // Opens a numeric keyboard.
                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  labelText: 'Number of boxes',
                ),

                // Checks whether the entered value is a positive integer.
                validator: (v) =>
                    int.tryParse(v ?? '') == null ||
                            int.parse(v!) <= 0
                        ? 'Enter a positive number'
                        : null,
              ),

              // Adds vertical spacing.
              const SizedBox(height: 10),

              // Input field for investment amount.
              TextFormField(
                controller: amount,

                // Opens a numeric keyboard that supports decimal values.
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),

                decoration: const InputDecoration(
                  labelText: 'Investment amount (₹)',
                ),

                // Checks whether the amount is a valid number
                // and is not negative.
                validator: (v) =>
                    double.tryParse(v ?? '') == null ||
                            double.parse(v!) < 0
                        ? 'Enter a valid amount'
                        : null,
              ),
            ],
          ),
        ),

        // Buttons displayed at the bottom of the dialog.
        actions: [

          // Cancel button closes the dialog and returns false.
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),

          // Save button validates the form.
          FilledButton(
            onPressed: () {

              // If all fields are valid, close the dialog and return true.
              if (form.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Checks whether the user pressed Save and validation succeeded.
    if (result == true) {
      try {

        // Calls FirestoreService to save the new category.
        // Converts entered text into integer and double values.
        await ref.read(firestoreProvider).addCategory(
          name.text,
          int.parse(boxes.text),
          double.parse(amount.text),
        );

      } catch (e) {

        // Checks whether the screen is still active before showing a message.
        if (context.mounted) {

          // Displays an error message if saving fails.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }

    // Releases the resources used by the text controllers.
    name.dispose();
    boxes.dispose();
    amount.dispose();
  }


  // build() creates the screen UI.
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Watches categoriesProvider for category data and updates automatically.
    final data = ref.watch(categoriesProvider);

    // Scaffold provides the basic page structure.
    return Scaffold(

      // Floating button to add a new category.
      floatingActionButton: FloatingActionButton.extended(

        // Only admin users can add categories.
        // Other users cannot trigger the add operation.
        onPressed: user.role == 'admin'
            ? () => _add(context, ref)
            : null,

        // Plus icon on the button.
        icon: const Icon(Icons.add),

        // Button text.
        label: const Text('Add category'),
      ),

      // Handles the loading, error, and successful data states.
      body: data.when(

        // Displays a loading indicator while categories are being fetched.
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // Displays an error if fetching categories fails.
        error: (e, _) => Center(
          child: Text('$e'),
        ),

        // Runs when category data is successfully received.
        data: (items) =>

            // Checks whether the category list is empty.
            items.isEmpty
                ? const Center(
                    child: Text('No bulk categories yet.'),
                  )

                // Displays categories in a scrollable list.
                : ListView.builder(
                    padding: const EdgeInsets.all(16),

                    // Total number of category items.
                    itemCount: items.length,

                    // Builds each category item separately.
                    itemBuilder: (context, i) {

                      // Gets the category at the current list position.
                      final c = items[i];

                      // Card displays category information.
                      return Card(
                        child: ListTile(

                          // Icon displayed on the left.
                          leading: const CircleAvatar(
                            child: Icon(Icons.inventory_2_outlined),
                          ),

                          // Displays the category name.
                          title: Text(c.name),

                          // Displays the number of boxes and investment.
                          subtitle: Text(
                            '${c.numberOfBoxes} boxes • Investment ${money(c.amount)}',
                          ),

                          // Generate one QR identity for each box in this category.
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                money(c.amount),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                tooltip: 'Generate missing box QR codes',
                                icon: const Icon(Icons.qr_code_2),
                                onPressed: () async {
                                  try {
                                    final count = await ref
                                        .read(firestoreProvider)
                                        .generateMissingBoxes(c);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(count == 0
                                            ? 'All ${c.numberOfBoxes} box QR codes already exist.'
                                            : 'Generated $count box QR codes.'),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('QR generation failed: $e')),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}