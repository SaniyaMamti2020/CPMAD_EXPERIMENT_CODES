import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/providers.dart';
import '../models/app_user.dart';

class BoxesScreen extends ConsumerWidget {
  const BoxesScreen({super.key, required this.user, required this.onBoxScanned});
  final AppUser user;
  final ValueChanged<Map<String, dynamic>> onBoxScanned;

  Future<void> _scan(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _BoxScannerScreen()),
    );
    if (!context.mounted || result == null) return;

    final id = result.startsWith('BOXID:') ? result.substring(6) : result;
    try {
      final box = await ProviderScope.containerOf(context, listen: false)
          .read(firestoreProvider)
          .getBox(id);
      if (!context.mounted) return;
      if (box == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Box not found.')),
        );
        return;
      }
      // Record every intentional successful scan independently of order
      // creation. A later cancellation must not remove this scan from reports.
      await ProviderScope.containerOf(context, listen: false)
          .read(firestoreProvider)
          .recordBoxScan(id);
      if (!context.mounted) return;

      // Boxes are reusable: hand the box to HomeScreen and switch to its
      // Orders tab. Do not push a standalone OrdersScreen, or its bottom
      // navigation bar will be outside the main application shell.
      onBoxScanned(box);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load box: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boxes = ref.watch(boxesProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _scan(context),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan box'),
      ),
      body: boxes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No box QR codes generated yet.'))
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .78,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final box = items[index];
                  final id = box['id'] as String;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Expanded(
                            child: QrImageView(
                              data: 'BOXID:$id',
                              version: QrVersions.auto,
                              size: 180,
                            ),
                          ),
                          Text(
                            box['boxCode']?.toString() ?? id,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            box['categoryName']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text('Status: ${box['status'] ?? 'Available'}'),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BoxDetailsScreen(box: box),
                              ),
                            ),
                            child: const Text('View box'),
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

class _BoxScannerScreen extends StatelessWidget {
  const _BoxScannerScreen();

  @override
  Widget build(BuildContext context) {
    var handled = false;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan box QR code')),
      body: MobileScanner(
        onDetect: (capture) {
          if (handled) return;
          final value = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
          if (value == null || value.isEmpty) return;
          handled = true;
          Navigator.of(context).pop(value);
        },
      ),
    );
  }
}

class BoxDetailsScreen extends StatelessWidget {
  const BoxDetailsScreen({super.key, required this.box});
  final Map<String, dynamic> box;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Box details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: QrImageView(
              data: 'BOXID:${box['id']}',
              size: 220,
              version: QrVersions.auto,
            ),
          ),
          const SizedBox(height: 20),
          _detail('Box code', box['boxCode']),
          _detail('Unique ID', box['id']),
          _detail('Category', box['categoryName']),
          _detail('Status', box['status'] ?? 'Available'),
          _detail('Total QR scans / box opens', box['scanCount'] ?? 0),
          const SizedBox(height: 12),
          const Text('Order history', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: ProviderScope.containerOf(context, listen: false)
                .read(firestoreProvider).watchOrdersForBox(box['id'].toString()),
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text('Unable to load box earnings: ${snapshot.error}');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final history = snapshot.data!;
              final total = history.fold<double>(0, (sum, order) =>
                  sum + ((order['totalAmount'] as num?)?.toDouble() ?? 0));
              final collected = history.fold<double>(0, (sum, order) =>
                  sum + ((order['partialAmount'] as num?)?.toDouble() ?? 0));
              final pending = history.fold<double>(0, (sum, order) =>
                  sum + ((order['pendingAmount'] as num?)?.toDouble() ?? 0));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(child: ListTile(title: const Text('Total order value'), trailing: Text('₹${total.toStringAsFixed(2)}'))),
                  Card(child: ListTile(title: const Text('Collected'), trailing: Text('₹${collected.toStringAsFixed(2)}'))),
                  Card(child: ListTile(title: const Text('Pending'), trailing: Text('₹${pending.toStringAsFixed(2)}'))),
                  Text('${history.length} order(s) linked to this box'),
                  ...history.map((order) => Card(
                    child: ListTile(
                      title: Text(order['customerName']?.toString() ?? 'Customer'),
                      subtitle: Text('${order['paymentStatus'] ?? 'Pending'} • ${order['createdAt'] == null ? '' : order['createdAt'].toString()}'),
                      trailing: Text('₹${((order['totalAmount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}'),
                    ),
                  )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, dynamic value) => Card(
        child: ListTile(
          title: Text(label),
          subtitle: SelectableText(value?.toString() ?? '-'),
        ),
      );
}
