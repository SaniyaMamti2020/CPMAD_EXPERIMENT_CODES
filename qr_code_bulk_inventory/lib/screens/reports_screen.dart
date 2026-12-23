// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports providers to access categories and orders from Firestore.
import '../providers/providers.dart';

// Imports utility functions for formatting currency.
import '../utils/format.dart';


// ConsumerWidget allows this screen to access Riverpod providers.
class ReportsScreen extends ConsumerWidget {

  // Constructor of ReportsScreen.
  const ReportsScreen({super.key});

  // build() creates the Reports screen UI.
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Watches category data from Firestore.
    final cats = ref.watch(categoriesProvider);

    // Watches order data from Firestore.
    final orders = ref.watch(ordersProvider);
    final boxRecords = ref.watch(boxesProvider);


    // Handles category provider states: loading, error and data.
    return cats.when(

      // Displays loading indicator while categories are loading.
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      // Displays an error if categories cannot be loaded.
      error: (e, _) => Center(
        child: Text('$e'),
      ),

      // Executes when category data is available.
      data: (c) => orders.when(

        // Displays loading indicator while orders are loading.
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // Displays an error if orders cannot be loaded.
        error: (e, _) => Center(
          child: Text('$e'),
        ),

        // Executes when order data is available.
        data: (o) => boxRecords.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Unable to load box scan totals: $e')),
          data: (boxItems) {

          // Calculates total investment by adding the amount
          // invested in every inventory category.
          final investment = c.fold<double>(
            0,
            (s, x) => s + x.amount,
          );

          // Calculates total collected money from all orders.
          final collected = o.fold<double>(
            0,
            (s, x) => s + x.collectedAmount,
          );

          // Calculates total pending money from all orders.
          final pending = o.fold<double>(
            0,
            (s, x) => s + x.pendingAmount,
          );

          // Calculates the difference between collected money
          // and total investment.
          final profit = collected - investment;

          // Calculates the total number of inventory boxes.
          final boxes = c.fold<int>(
            0,
            (s, x) => s + x.numberOfBoxes,
          );

          // Calculates the total number of boxes sold.
          final used = o.fold<int>(
            0,
            (s, x) => s + x.boxesPurchased,
          );

          // Total successful QR scans (including repeat scans of the same box).
          final totalBoxScans = boxItems.fold<int>(
            0,
            (sum, box) => sum + ((box['scanCount'] as num?)?.toInt() ?? 0),
          );

          // Number of distinct physical boxes that have been scanned at least once.
          final uniqueBoxesOpened = boxItems.where(
            (box) => ((box['scanCount'] as num?)?.toInt() ?? 0) > 0,
          ).length;


          // Returns a scrollable list containing report information.
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              // Heading of the reports screen.
              Text(
                'Financial & Inventory Reports',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 16),

              // Displays total investment.
              _ReportTile(
                'Total investment',
                money(investment),
                Icons.account_balance_wallet,
              ),

              // Displays total collected money.
              _ReportTile(
                'Collected money',
                money(collected),
                Icons.payments,
              ),

              // Displays total pending payments.
              _ReportTile(
                'Pending amount',
                money(pending),
                Icons.hourglass_bottom,
              ),

              // Displays profit if collected money is greater
              // than or equal to investment.
              // Otherwise, displays remaining investment.
              _ReportTile(
                profit >= 0
                    ? 'Profit'
                    : 'Remaining investment',

                // abs() converts a negative value into positive.
                money(profit.abs()),

                Icons.trending_up,
              ),

              // Displays the total number of customer orders.
              _ReportTile(
                'Total orders',
                '${o.length}',
                Icons.receipt_long,
              ),

              // Counts every intentional successful QR scan, including repeats.
              _ReportTile(
                'Total box scans / opens',
                '$totalBoxScans',
                Icons.qr_code_scanner,
              ),

              // Counts distinct physical boxes scanned at least once.
              _ReportTile(
                'Unique boxes opened',
                '$uniqueBoxesOpened',
                Icons.inventory_2_outlined,
              ),

              // Displays the number of boxes sold and total boxes.
              _ReportTile(
                'Boxes sold / total',
                '$used / $boxes',
                Icons.inventory_2,
              ),

              // Displays the number of boxes remaining.
              _ReportTile(
                'Boxes available',
                '${boxes - used}',
                Icons.inventory,
              ),

              const SizedBox(height: 20),

              // Heading for category-wise investment details.
              Text(
                'Category investments',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              // Creates a ListTile for every inventory category.
              ...c.map(
                (x) => ListTile(

                  // Displays category name.
                  title: Text(x.name),

                  // Displays number of boxes in that category.
                  subtitle: Text('${x.numberOfBoxes} boxes'),

                  // Displays the investment amount for that category.
                  trailing: Text(money(x.amount)),
                ),
              ),
            ],
          );
          },
        ),
      ),
    );
  }
}


// Private reusable widget for displaying individual report items.
class _ReportTile extends StatelessWidget {

  // Constructor receives the label, value and icon.
  const _ReportTile(
    this.label,
    this.value,
    this.icon,
  );

  // Stores the report heading.
  final String label;

  // Stores the report value.
  final String value;

  // Stores the icon displayed with the report.
  final IconData icon;


  // Builds the report card.
  @override
  Widget build(BuildContext context) {

    // Card provides a separate visual container for each report.
    return Card(
      child: ListTile(

        // Displays the icon on the left.
        leading: Icon(icon),

        // Displays the report name.
        title: Text(label),

        // Displays the report value on the right.
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}