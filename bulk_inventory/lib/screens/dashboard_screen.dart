// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports the AppUser model to access logged-in user details.
import '../models/app_user.dart';

// Imports providers to get category and order data.
import '../providers/providers.dart';

// Imports functions for formatting money and dates.
import '../utils/format.dart';

// Imports the payment status chip widget.
import '../widgets/status_chip.dart';


// DashboardScreen displays the overall summary of the inventory system.
// ConsumerWidget allows this screen to access Riverpod providers.
class DashboardScreen extends ConsumerWidget {

  // Constructor receives the logged-in user's details.
  const DashboardScreen({super.key, required this.user});

  // Stores the current user's information.
  final AppUser user;

  // build() creates the dashboard user interface.
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Watches category and order providers.
    // The screen updates automatically when their data changes.
    final cats = ref.watch(categoriesProvider);
    final ords = ref.watch(ordersProvider);

    // Handles the three possible states of category data.
    return cats.when(

      // Displays a loading indicator while categories are loading.
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      // Displays an error if category data cannot be fetched.
      error: (e, _) => Center(
        child: Text('Categories: $e'),
      ),

      // Runs when category data is successfully received.
      data: (categories) => ords.when(

        // Displays a loading indicator while orders are loading.
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // Displays an error if order data cannot be fetched.
        error: (e, _) => Center(
          child: Text('Orders: $e'),
        ),

        // Runs when order data is successfully received.
        data: (orders) {

          // Calculates total investment by adding the amount
          // invested in every category.
          final investment = categories.fold<double>(
            0,
            (s, c) => s + c.amount,
          );

          // Calculates total collected money from all orders.
          final collected = orders.fold<double>(
            0,
            (s, o) => s + o.collectedAmount,
          );

          // Calculates the total pending payment from all orders.
          final pending = orders.fold<double>(
            0,
            (s, o) => s + o.pendingAmount,
          );

          // Calculates remaining investment after subtracting
          // collected money from total investment.
          final remaining = investment - collected;

          // Filters orders created today using the isToday() function.
          final today = orders
              .where((o) => isToday(o.createdAt))
              .toList();

          // Creates a Map to store the number of boxes sold
          // for each category.
          // Key = category ID, Value = boxes purchased.
          final used = <String, int>{};

          // Loops through all customer orders.
          for (final o in orders) {

            // Gets the previously sold boxes for this category.
            // If no boxes were sold, the default value is 0.
            final current = used[o.categoryId] ?? 0;

            // Adds the current order's purchased boxes
            // to the total sold boxes for that category.
            used[o.categoryId] =
                current + o.boxesPurchased.toInt();
          }

          // Calculates the total number of boxes across all categories.
          final totalBoxes = categories.fold<int>(
            0,
            (s, c) => s + c.numberOfBoxes,
          );

          // Calculates available boxes by subtracting sold boxes
          // from the total boxes in each category.
          final available = categories.fold<int>(
            0,
            (s, c) =>
                s + (c.numberOfBoxes - (used[c.id] ?? 0)),
          );

          // Finds the number of unique customers using mobile numbers.
          // toSet() removes duplicate mobile numbers.
          final customers =
              orders.map((o) => o.mobile).toSet().length;

          // Returns the dashboard UI as a scrollable list.
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              // Main dashboard heading.
              Text(
                'Overview',
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 16),

              // LayoutBuilder checks the available screen width
              // and adjusts the number of dashboard columns.
              LayoutBuilder(
                builder: (context, constraints) {

                  // Uses 3 columns for wide screens,
                  // 2 columns for medium screens,
                  // and 1 column for narrow screens.
                  final count =
                      constraints.maxWidth > 1000
                          ? 3
                          : constraints.maxWidth > 620
                              ? 2
                              : 1;

                  // Creates a list of dashboard metrics.
                  final metrics = [

                    // Displays total investment.
                    _Metric(
                      'Total Investment',
                      money(investment),
                      Icons.account_balance_wallet_outlined,
                    ),

                    // Displays total pending payment.
                    _Metric(
                      'Pending Amount',
                      money(pending),
                      Icons.pending_actions,
                      color: Colors.deepOrange,
                    ),

                    // If remaining investment is positive or zero,
                    // display Remaining Investment.
                    // Otherwise, display Profit.
                    _Metric(
                      remaining >= 0
                          ? 'Remaining Investment'
                          : 'Profit',

                      // abs() converts a negative value into positive.
                      money(remaining.abs()),

                      Icons.trending_up,

                      // Changes the color based on the calculation.
                      color: remaining >= 0
                          ? Colors.blue
                          : Colors.green,
                    ),

                    // Displays the number of unique customers.
                    _Metric(
                      'Total Customers',
                      '$customers',
                      Icons.people_outline,
                    ),

                    // Displays the number of orders created today.
                    _Metric(
                      "Today's Orders",
                      '${today.length}',
                      Icons.receipt_long_outlined,
                    ),

                    // Displays available boxes and total boxes.
                    _Metric(
                      'Boxes Available / Total',
                      '$available / $totalBoxes',
                      Icons.inventory_2_outlined,
                    ),
                  ];

                  // GridView.count displays dashboard metrics in a grid.
                  return GridView.count(

                    // Number of columns in the grid.
                    crossAxisCount: count,

                    // Allows the grid to take only the required height.
                    shrinkWrap: true,

                    // Prevents the grid from scrolling separately.
                    physics:
                        const NeverScrollableScrollPhysics(),

                    // Adjusts card proportions based on screen width.
                    childAspectRatio:
                        count == 1 ? 3.2 : 2.2,

                    // Horizontal spacing between cards.
                    crossAxisSpacing: 12,

                    // Vertical spacing between cards.
                    mainAxisSpacing: 12,

                    // Converts each metric into a dashboard card.
                    children: metrics.map((m) => Card(

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        // Row places the icon and text side by side.
                        child: Row(
                          children: [

                            // Circular background for the metric icon.
                            CircleAvatar(

                              // Uses a light version of the icon color.
                              backgroundColor:
                                  (m.color ??
                                      Theme.of(context)
                                          .colorScheme.primary)
                                      .withValues(alpha: 0.12),

                              // Displays the metric icon.
                              child: Icon(
                                m.icon,
                                color: m.color ??
                                    Theme.of(context)
                                        .colorScheme.primary,
                              ),
                            ),

                            const SizedBox(width: 14),

                            // Expanded takes the remaining horizontal space.
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [

                                  // Displays the metric name.
                                  Text(
                                    m.label,
                                    style: Theme.of(context)
                                        .textTheme.bodyMedium,
                                  ),

                                  const SizedBox(height: 4),

                                  // Displays the metric value in bold.
                                  Text(
                                    m.value,
                                    style: Theme.of(context)
                                        .textTheme.titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )).toList(),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Heading for today's customer orders.
              Text(
                "Today's Order List",
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 10),

              // Displays a message if no orders were created today.
              if (today.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No orders created today.'),
                  ),
                ),

              // Displays each order created today.
              ...today.map((o) => Card(

                child: ListTile(

                  // Displays the customer's name.
                  title: Text(o.customerName),

                  // Displays mobile number, payment type, and order date.
                  subtitle: Text(
                    '${o.mobile} • ${o.paymentType} • '
                    '${dateTime(o.createdAt)}',
                  ),

                  // Displays total order amount and payment status.
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [

                      // Displays total order amount.
                      Text(
                        money(o.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // Displays payment status using a custom widget.
                      StatusChip(o.paymentStatus),
                    ],
                  ),
                ),
              )),

              const SizedBox(height: 12),

              // Displays the total collected money.
              Text(
                'Collected money: ${money(collected)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          );
        },
      ),
    );
  }
}


// Private helper class used to store dashboard metric information.
// The underscore means this class is private to this Dart file.
class _Metric {

  // Constructor receives metric label, value, icon, and optional color.
  const _Metric(
    this.label,
    this.value,
    this.icon, {
    this.color,
  });

  // Stores the metric title.
  final String label;

  // Stores the metric value as formatted text.
  final String value;

  // Stores the icon displayed with the metric.
  final IconData icon;

  // Stores an optional icon color.
  // '?' means the color can be null.
  final Color? color;
}