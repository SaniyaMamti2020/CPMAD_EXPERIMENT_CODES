import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/category.dart';
import '../models/order.dart';
import '../providers/providers.dart';
import '../utils/format.dart';
import '../widgets/status_chip.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key, required this.user});

  final AppUser user;

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    List<InventoryCategory> categories,
    List<CustomerOrder> orders,
  ) async {
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a category before creating an order.'),
        ),
      );
      return;
    }

    final name = TextEditingController(),
        mobile = TextEditingController(),
        boxes = TextEditingController(text: '1'),
        total = TextEditingController(),
        paid = TextEditingController(text: '0'),
        desc = TextEditingController();

    String categoryId = categories.first.id;
    String type = 'Cash';

    final form = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Create order'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Customer name',
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: mobile,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile (10 digits)',
                      ),
                      validator: (v) =>
                          v == null ||
                                  !RegExp(r'^[0-9]{10}$').hasMatch(v)
                              ? 'Enter 10 digits'
                              : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Bulk Category',
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setLocal(
                        () => categoryId = v!,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: boxes,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Boxes purchased',
                      ),
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ||
                                  int.parse(v!) <= 0
                              ? 'Enter positive boxes'
                              : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: total,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Order total (₹)',
                      ),
                      validator: (v) =>
                          double.tryParse(v ?? '') == null ||
                                  double.parse(v!) <= 0
                              ? 'Enter a valid total'
                              : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: paid,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount collected now (₹)',
                      ),
                      validator: (v) {
                        final p = double.tryParse(v ?? '');
                        final t = double.tryParse(total.text);

                        return p == null ||
                                t == null ||
                                p < 0 ||
                                p > t
                            ? 'Must be between ₹0 and order total'
                            : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Payment type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Cash',
                          child: Text('Cash'),
                        ),
                        DropdownMenuItem(
                          value: 'UPI',
                          child: Text('UPI'),
                        ),
                      ],
                      onChanged: (v) => setLocal(
                        () => type = v!,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: desc,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText:
                            'Pending payment description (optional)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      try {
        final cat = categories.firstWhere(
          (c) => c.id == categoryId,
        );

        await ref.read(firestoreProvider).saveOrder(
              customerName: name.text,
              mobile: mobile.text,
              category: cat,
              boxes: int.parse(boxes.text),
              total: double.parse(total.text),
              paid: double.parse(paid.text),
              paymentType: type,
              description: desc.text,
              existingOrders: orders,
            );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }

    name.dispose();
    mobile.dispose();
    boxes.dispose();
    total.dispose();
    paid.dispose();
    desc.dispose();
  }

  Future<void> _payment(
    BuildContext context,
    WidgetRef ref,
    CustomerOrder order,
  ) async {
    final paid = TextEditingController(
      text: order.collectedAmount.toStringAsFixed(2),
    );

    final desc = TextEditingController(
      text: order.description,
    );

    String type = order.paymentType;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            'Update payment • ${order.customerName}',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order total: ${money(order.totalAmount)}'),
              const SizedBox(height: 12),
              TextField(
                controller: paid,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Total collected to date (₹)',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(
                  labelText: 'Payment type',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Cash',
                    child: Text('Cash'),
                  ),
                  DropdownMenuItem(
                    value: 'UPI',
                    child: Text('UPI'),
                  ),
                ],
                onChanged: (v) => setLocal(
                  () => type = v!,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: desc,
                decoration: const InputDecoration(
                  labelText: 'Pending description',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      try {
        await ref.read(firestoreProvider).recordPayment(
              order,
              double.parse(paid.text),
              type,
              desc.text,
            );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }

    paid.dispose();
    desc.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final ords = ref.watch(ordersProvider);

    return cats.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (e, _) => Center(
        child: Text('$e'),
      ),
      data: (categories) => ords.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('$e'),
        ),
        data: (orders) => Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _create(
              context,
              ref,
              categories,
              orders,
            ),
            icon: const Icon(Icons.add),
            label: const Text('New order'),
          ),
          body: orders.isEmpty
              ? const Center(
                  child: Text('No orders yet.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, i) {
                    final o = orders[i];

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    o.customerName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                StatusChip(o.paymentStatus),
                              ],
                            ),
                            Text(
                              '${o.mobile} • ${o.categoryName} • ${o.boxesPurchased} boxes',
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Total ${money(o.totalAmount)}  •  '
                              'Collected ${money(o.collectedAmount)}  •  '
                              'Pending ${money(o.pendingAmount)}',
                            ),
                            Text(
                              '${o.paymentType} • ${dateTime(o.createdAt)}',
                            ),
                            if (o.description.isNotEmpty)
                              Text(
                                'Pending note: ${o.description}',
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _payment(
                                  context,
                                  ref,
                                  o,
                                ),
                                icon: const Icon(
                                  Icons.payments_outlined,
                                ),
                                label: const Text('Update payment'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}