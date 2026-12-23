// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports AppUser model to access logged-in user details.
import '../models/app_user.dart';

// Imports providers to access Firebase Authentication.
import '../providers/providers.dart';

// Imports the dashboard screen.
import 'dashboard_screen.dart';

// Imports the categories screen.
import 'categories_screen.dart';

// Imports the orders screen.
import 'orders_screen.dart';

// Imports the reports screen.
import 'reports_screen.dart';
import 'boxes_screen.dart';


// HomeScreen is the main screen displayed after successful login.
// ConsumerStatefulWidget allows us to use Riverpod and maintain changing UI state.
class HomeScreen extends ConsumerStatefulWidget {

  // Constructor receives the logged-in user's details.
  const HomeScreen({super.key, required this.user});

  // Stores the logged-in user's information.
  final AppUser user;

  // Creates the state object for this screen.
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}


// State class manages the changing data of HomeScreen.
class _HomeScreenState extends ConsumerState<HomeScreen> {

  // Stores the index of the currently selected navigation page.
  // Initially 0 means Dashboard is selected.
  int index = 0;

  // Holds a scanned box while switching to the Orders tab inside this shell.
  Map<String, dynamic>? _pendingScannedBox;

  // build() creates the user interface.
  @override
  Widget build(BuildContext context) {

    // Creates a list containing all four application screens.
    // widget.user accesses the user passed to HomeScreen.
    final pages = [
      DashboardScreen(user: widget.user),
      CategoriesScreen(user: widget.user),
      OrdersScreen(
        key: const ValueKey('main-orders-screen'),
        user: widget.user,
        scannedBox: _pendingScannedBox,
        onScannedBoxHandled: () {
          if (mounted) setState(() => _pendingScannedBox = null);
        },
      ),
      const ReportsScreen(),
      BoxesScreen(
        user: widget.user,
        onBoxScanned: (box) {
          setState(() {
            _pendingScannedBox = box;
            index = 2; // Show Orders inside the existing bottom-navigation shell.
          });
        },
      ),
    ];

    // Scaffold provides the basic structure of the home page.
    return Scaffold(

      // AppBar displays the application title and user actions.
      appBar: AppBar(

        // Application title shown at the top.
        title: const Text('Bulk Inventory & Orders'),

        // Actions displayed on the right side of the AppBar.
        actions: [

          // Adds horizontal spacing around the user information.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),

            // Centers the user's name and role vertically.
            child: Center(
              child: Text(
                // Displays the user's name and role.
                // toUpperCase() converts the role into capital letters.
                '${widget.user.name} • ${widget.user.role.toUpperCase()}',
              ),
            ),
          ),

          // Logout button.
          IconButton(

            // Text shown when the user hovers over the button.
            tooltip: 'Sign out',

            // Signs the current user out of Firebase Authentication.
            onPressed: () =>
                ref.read(authProvider).signOut(),

            // Logout icon.
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      // SafeArea prevents content from overlapping system areas
      // such as the status bar or device cutouts.
      body: SafeArea(

        // Displays the screen corresponding to the selected index.
        child: pages[index],
      ),

      // Bottom navigation bar used to switch between screens.
      bottomNavigationBar: NavigationBar(

        // Highlights the currently selected navigation item.
        selectedIndex: index,

        // Called whenever the user selects another navigation item.
        onDestinationSelected: (v) {

          // Updates the selected index and rebuilds the UI.
          setState(() => index = v);
        },

        // Defines the four navigation destinations.
        destinations: const [

          // Dashboard navigation button.
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),

          // Categories navigation button.
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            label: 'Categories',
          ),

          // Orders navigation button.
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),

          // Reports navigation button.
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Reports',
          ),

          // Box QR codes and scanner.
          NavigationDestination(
            icon: Icon(Icons.qr_code_2),
            label: 'Boxes',
          ),
        ],
      ),
    );
  }
}