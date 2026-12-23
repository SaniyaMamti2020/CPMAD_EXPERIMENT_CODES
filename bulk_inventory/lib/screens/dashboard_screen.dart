import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../providers/providers.dart';
import '../utils/format.dart';
import '../widgets/status_chip.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final ords = ref.watch(ordersProvider);

    return cats.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (e, _) => Center(
        child: Text('Categories: $e'),
      ),
      data: (categories) => ords.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('Orders: $e'),
        ),
        data: (orders) {
          final investment = categories.fold<double>(
            0,
            (s, c) => s + c.amount,
          );

          final collected = orders.fold<double>(
            0,
            (s, o) => s + o.collectedAmount,
          );

          final pending = orders.fold<double>(
            0,
            (s, o) => s + o.pendingAmount,
          );

          final remaining = investment - collected;

          final today = orders
              .where((o) => isToday(o.createdAt))
              .toList();

          final used = <String, int>{};

          for (final o in orders) {
            final current = used[o.categoryId] ?? 0;
            used[o.categoryId] =
                current + o.boxesPurchased.toInt();
          }

          final totalBoxes = categories.fold<int>(
            0,
            (s, c) => s + c.numberOfBoxes,
          );

          final available = categories.fold<int>(
            0,
            (s, c) =>
                s + (c.numberOfBoxes - (used[c.id] ?? 0)),
          );

          final customers =
              orders.map((o) => o.mobile).toSet().length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Overview',
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 16),

              LayoutBuilder(
                builder: (context, constraints) {
                  final count = constraints.maxWidth > 1000
                      ? 3
                      : constraints.maxWidth > 620
                          ? 2
                          : 1;

                  final metrics = [
                    _Metric(
                      'Total Investment',
                      money(investment),
                      Icons.account_balance_wallet_outlined,
                    ),
                    _Metric(
                      'Pending Amount',
                      money(pending),
                      Icons.pending_actions,
                      color: Colors.deepOrange,
                    ),
                    _Metric(
                      remaining >= 0
                          ? 'Remaining Investment'
                          : 'Profit',
                      money(remaining.abs()),
                      Icons.trending_up,
                      color: remaining >= 0
                          ? Colors.blue
                          : Colors.green,
                    ),
                    _Metric(
                      'Total Customers',
                      '$customers',
                      Icons.people_outline,
                    ),
                    _Metric(
                      "Today's Orders",
                      '${today.length}',
                      Icons.receipt_long_outlined,
                    ),
                    _Metric(
                      'Boxes Available / Total',
                      '$available / $totalBoxes',
                      Icons.inventory_2_outlined,
                    ),
                  ];

                  return GridView.count(
                    crossAxisCount: count,
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    childAspectRatio:
                        count == 1 ? 3.2 : 2.2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: metrics.map((m) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  (m.color ??
                                          Theme.of(context)
                                              .colorScheme.primary)
                                      .withValues(alpha: 0.12),
                              child: Icon(
                                m.icon,
                                color: m.color ??
                                    Theme.of(context)
                                        .colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.label,
                                    style: Theme.of(context)
                                        .textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 4),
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

              Text(
                "Today's Order List",
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 10),

              if (today.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No orders created today.'),
                  ),
                ),

              ...today.map((o) => Card(
                child: ListTile(
                  title: Text(o.customerName),
                  subtitle: Text(
                    '${o.mobile} • ${o.paymentType} • '
                    '${dateTime(o.createdAt)}',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        money(o.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      StatusChip(o.paymentStatus),
                    ],
                  ),
                ),
              )),

              const SizedBox(height: 12),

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

class _Metric {
  const _Metric(
    this.label,
    this.value,
    this.icon, {
    this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
}