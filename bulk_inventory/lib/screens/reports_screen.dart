import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../utils/format.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final orders = ref.watch(ordersProvider);

    return cats.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (e, _) => Center(
        child: Text('$e'),
      ),
      data: (c) => orders.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('$e'),
        ),
        data: (o) {
          final investment = c.fold<double>(
            0,
            (s, x) => s + x.amount,
          );

          final collected = o.fold<double>(
            0,
            (s, x) => s + x.collectedAmount,
          );

          final pending = o.fold<double>(
            0,
            (s, x) => s + x.pendingAmount,
          );

          final profit = collected - investment;

          final boxes = c.fold<int>(
            0,
            (s, x) => s + x.numberOfBoxes,
          );

          final used = o.fold<int>(
            0,
            (s, x) => s + x.boxesPurchased,
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Financial & Inventory Reports',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 16),

              _ReportTile(
                'Total investment',
                money(investment),
                Icons.account_balance_wallet,
              ),

              _ReportTile(
                'Collected money',
                money(collected),
                Icons.payments,
              ),

              _ReportTile(
                'Pending amount',
                money(pending),
                Icons.hourglass_bottom,
              ),

              _ReportTile(
                profit >= 0
                    ? 'Profit'
                    : 'Remaining investment',
                money(profit.abs()),
                Icons.trending_up,
              ),

              _ReportTile(
                'Total orders',
                '${o.length}',
                Icons.receipt_long,
              ),

              _ReportTile(
                'Boxes sold / total',
                '$used / $boxes',
                Icons.inventory_2,
              ),

              _ReportTile(
                'Boxes available',
                '${boxes - used}',
                Icons.inventory,
              ),

              const SizedBox(height: 20),

              Text(
                'Category investments',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              ...c.map(
                (x) => ListTile(
                  title: Text(x.name),
                  subtitle: Text('${x.numberOfBoxes} boxes'),
                  trailing: Text(money(x.amount)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile(
    this.label,
    this.value,
    this.icon,
  );

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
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