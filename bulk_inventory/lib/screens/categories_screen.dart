import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../providers/providers.dart';
import '../utils/format.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key, required this.user});
  final AppUser user;
  Future<void> _add(BuildContext context, WidgetRef ref) async {

    final name = TextEditingController();
    final boxes = TextEditingController();
    final amount = TextEditingController();

    final form = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: const Text('Add bulk category'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Category name',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Required'
                        : null,
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: boxes,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of boxes',
                ),
                validator: (v) =>int.tryParse(v ?? '') == null || int.parse(v!) <= 0 ? 'Enter a positive number' : null,
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Investment amount (₹)',
                ),
                validator: (v) =>
                    double.tryParse(v ?? '') == null || double.parse(v!) < 0 ? 'Enter a valid amount' : null,
              ),
            ],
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
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == true) {
      try {
        await ref.read(firestoreProvider).addCategory(
          name.text,
          int.parse(boxes.text),
          double.parse(amount.text),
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
    boxes.dispose();
    amount.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(categoriesProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: user.role == 'admin' ? () => _add(context, ref) : null,
        icon: const Icon(Icons.add),
        label: const Text('Add category'),
      ),
      body: data.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('$e'),
        ),
        data: (items) => items.isEmpty? const Center(
          child: Text('No bulk categories yet.'),): 
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.inventory_2_outlined),
                  ),
                  title: Text(c.name),
                  subtitle: Text(
                    '${c.numberOfBoxes} boxes • Investment ${money(c.amount)}',
                  ),
                  trailing: Text(
                    money(c.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
      ),
    );
  }
}