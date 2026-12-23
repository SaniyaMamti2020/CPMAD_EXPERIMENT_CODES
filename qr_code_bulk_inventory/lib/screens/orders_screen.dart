// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Imports Riverpod for state management.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports the AppUser model.
import '../models/app_user.dart';

// Imports the InventoryCategory model.
import '../models/category.dart';

// Imports the CustomerOrder model.
import '../models/order.dart';

// Imports providers for accessing Firestore and live data.
import '../providers/providers.dart';

// Imports utility functions for formatting money and dates.
import '../utils/format.dart';

// Imports the custom payment status widget.
import '../widgets/status_chip.dart';


// ConsumerWidget allows this screen to access Riverpod providers.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, required this.user, this.scannedBox, this.onScannedBoxHandled});
  final AppUser user;
  final Map<String, dynamic>? scannedBox;
  final VoidCallback? onScannedBoxHandled;
  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  bool _scannedOrderDialogOpened = false;

  @override
  void didUpdateWidget(covariant OrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Allow each newly scanned box to trigger its own order dialog,
    // including repeated scans of the same physical box.
    final oldBoxId = oldWidget.scannedBox?['id']?.toString();
    final newBoxId = widget.scannedBox?['id']?.toString();
    if (newBoxId != null &&
        (oldBoxId == null || oldBoxId != newBoxId)) {
      _scannedOrderDialogOpened = false;
    }
  }

  Future<void> _showScanRequiredMessage() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Scan box first'),
        content: const Text(
          'Please scan a box QR code first before creating a new order.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Function to create a new customer order.
  // It receives context, Riverpod reference, categories and existing orders.
  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    List<InventoryCategory> categories,
    List<CustomerOrder> orders, {Map<String, dynamic>? scannedBox,}
  ) async {

    // Checks whether any inventory category exists.
    if (categories.isEmpty) {

      // Displays a message if no category is available.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a category before creating an order.'),
        ),
      );

      // Stops order creation.
      return;
    }

    // Creates controllers for all order input fields.
    final name = TextEditingController(),
        mobile = TextEditingController(),
        boxes = TextEditingController(text: '1'),
        total = TextEditingController(),
        paid = TextEditingController(text: '0'),
        desc = TextEditingController();

    // Use the QR box category; it is not user-editable for scanned orders.
    String categoryId = (scannedBox?['categoryId'] as String?) ?? categories.first.id;
    if (!categories.any((c) => c.id == categoryId)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('The scanned box category no longer exists.')));
      return;
    }
    if (scannedBox != null) boxes.text = '1';

    // Default payment method is Cash.
    String type = 'Cash';

    // Creates a key to validate the order form.
    final form = GlobalKey<FormState>();


    // Opens a dialog to collect order information.
    // showDialog<bool> returns true or false depending on the user's action.
    final ok = await showDialog<bool>(
      context: context,

      // StatefulBuilder allows the dialog's local state to update.
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(

          // Dialog heading.
          title: const Text('Create order'),

          content: SizedBox(
            width: 420,

            // Allows scrolling if the dialog content is too large.
            child: SingleChildScrollView(

              // Form groups input fields and handles validation.
              child: Form(
                key: form,

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // Customer name input.
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Customer name',
                      ),

                      // Name cannot be empty.
                      validator: (v) =>
                          v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                    ),

                    const SizedBox(height: 8),

                    // Customer mobile number input.
                    TextFormField(
                      controller: mobile,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile (10 digits)',
                      ),

                      // Regular expression checks for exactly 10 digits.
                      validator: (v) =>
                          v == null ||
                                  !RegExp(r'^[0-9]{10}$').hasMatch(v)
                              ? 'Enter 10 digits'
                              : null,
                    ),

                    const SizedBox(height: 8),

                    if (scannedBox != null) ...[
                      InputDecorator(decoration: const InputDecoration(labelText: 'Scanned box (locked)'), child: Text('${scannedBox['boxCode'] ?? scannedBox['id']}')),
                      const SizedBox(height: 8),
                    ] else ...[
                    // Dropdown for selecting an inventory category.
                    DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Bulk Category',
                      ),

                      // Creates one dropdown item for each category.
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),

                      // Updates the selected category.
                      onChanged: (v) => setLocal(
                        () => categoryId = v!,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Input for the number of boxes purchased.
                    TextFormField(
                      controller: boxes,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Boxes purchased',
                      ),

                      // Checks that boxes is a valid positive integer.
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ||
                                  int.parse(v!) <= 0
                              ? 'Enter positive boxes'
                              : null,
                    ),

                    const SizedBox(height: 8),
                    ],

                    // Input for the total order amount.
                    TextFormField(
                      controller: total,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Order total (₹)',
                      ),

                      // Checks that the total is a valid positive number.
                      validator: (v) =>
                          double.tryParse(v ?? '') == null ||
                                  double.parse(v!) <= 0
                              ? 'Enter a valid total'
                              : null,
                    ),

                    const SizedBox(height: 8),

                    // Input for the amount collected at the time of order.
                    TextFormField(
                      controller: paid,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount collected now (₹)',
                      ),

                      // Checks that collected payment is between zero
                      // and the total order amount.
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

                    // Dropdown for selecting the payment method.
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Payment type',
                      ),

                      // Available payment methods.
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

                      // Updates the selected payment method.
                      onChanged: (v) => setLocal(
                        () => type = v!,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Optional description for pending payment.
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

          // Dialog buttons.
          actions: [

            // Cancel button closes the dialog and returns false.
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),

            // Create button validates the form.
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {

                  // Closes the dialog and returns true if valid.
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );


    // Continues only if the user pressed Create and validation succeeded.
    if (ok == true) {

      try {

        // Finds the selected category using its ID.
        final cat = categories.firstWhere(
          (c) => c.id == categoryId,
        );

        // Calls Firestore service to save the new order.
        await ref.read(firestoreProvider).saveOrder(

          // Sends customer details.
          customerName: name.text,
          mobile: mobile.text,

          // Sends the selected category object.
          category: cat,

          // Converts text input into numeric values.
          boxes: int.parse(boxes.text),
          total: double.parse(total.text),
          paid: double.parse(paid.text),

          // Sends payment method and description.
          paymentType: type,
          description: desc.text,

          // Sends existing orders, potentially for inventory checks.
          existingOrders: orders,
          boxId: scannedBox?['id'] as String?,
          boxCode: scannedBox?['boxCode'] as String?,
        );

      } catch (e) {

        // Checks whether the screen is still active.
        if (context.mounted) {

          // Displays any order creation error.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }

    // Releases all text controller resources.
    name.dispose();
    mobile.dispose();
    boxes.dispose();
    total.dispose();
    paid.dispose();
    desc.dispose();
  }


  // Function to update payment details of an existing order.
  Future<void> _payment(
    BuildContext context,
    WidgetRef ref,
    CustomerOrder order,
  ) async {

    // Controller starts with the amount already collected.
    final paid = TextEditingController(
      text: order.collectedAmount.toStringAsFixed(2),
    );

    // Controller starts with the existing payment description.
    final desc = TextEditingController(
      text: order.description,
    );

    // Initially selects the order's existing payment method.
    String type = order.paymentType;


    // Opens the payment update dialog.
    final ok = await showDialog<bool>(
      context: context,

      // StatefulBuilder allows the payment dropdown to update.
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(

          // Shows the customer's name in the dialog title.
          title: Text(
            'Update payment • ${order.customerName}',
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Displays the original total order amount.
              Text('Order total: ${money(order.totalAmount)}'),

              const SizedBox(height: 12),

              // Input for the total amount collected to date.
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

              // Dropdown to update payment method.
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

                // Updates selected payment method.
                onChanged: (v) => setLocal(
                  () => type = v!,
                ),
              ),

              const SizedBox(height: 10),

              // Input for updating pending payment description.
              TextField(
                controller: desc,
                decoration: const InputDecoration(
                  labelText: 'Pending description',
                ),
              ),
            ],
          ),

          actions: [

            // Cancel button closes the dialog.
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),

            // Update button confirms the payment update.
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );


    // Performs the update only if the user confirmed.
    if (ok == true) {

      try {

        // Calls Firestore service to update payment information.
        await ref.read(firestoreProvider).recordPayment(

          // Existing order being updated.
          order,

          // Converts collected amount from text to double.
          double.parse(paid.text),

          // Sends selected payment method.
          type,

          // Sends updated description.
          desc.text,
        );

      } catch (e) {

        // Checks whether the screen is still active.
        if (context.mounted) {

          // Displays any payment update error.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }

    // Releases payment dialog controllers.
    paid.dispose();
    desc.dispose();
  }


  // build() creates the Orders screen UI.
  @override
  Widget build(BuildContext context) {

    // Watches category data from Firestore through Riverpod.
    final cats = ref.watch(categoriesProvider);

    // Watches order data from Firestore through Riverpod.
    final ords = ref.watch(ordersProvider);


    // Handles the category provider's loading, error and data states.
    return cats.when(

      // Shows a loading indicator while categories are loading.
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      // Displays an error if categories cannot be loaded.
      error: (e, _) => Center(
        child: Text('$e'),
      ),

      // Executes when category data is available.
      data: (categories) => ords.when(

        // Shows a loading indicator while orders are loading.
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // Displays an error if orders cannot be loaded.
        error: (e, _) => Center(
          child: Text('$e'),
        ),

        // Executes when order data is available.
        data: (orders) {
          if (widget.scannedBox != null && !_scannedOrderDialogOpened) {
            _scannedOrderDialogOpened = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _create(context, ref, categories, orders, scannedBox: widget.scannedBox)
                  .whenComplete(() {
                widget.onScannedBoxHandled?.call();
              });
            });
          }
          return Scaffold(

          // Floating button for creating a new order.
          floatingActionButton: FloatingActionButton.extended(

            // A new order must always be linked to a scanned box.
            onPressed: () {
              if (widget.scannedBox == null) {
                _showScanRequiredMessage();
                return;
              }
              _create(
                context,
                ref,
                categories,
                orders,
                scannedBox: widget.scannedBox,
              );
            },

            icon: const Icon(Icons.add),
            label: const Text('New order'),
          ),

          // Shows a message if there are no orders.
          body: orders.isEmpty
              ? const Center(
                  child: Text('No orders yet.'),
                )

              // Displays orders using ListView.builder.
              : ListView.builder(
                  padding: const EdgeInsets.all(12),

                  // Number of list items equals number of orders.
                  itemCount: orders.length,

                  // Builds each order card.
                  itemBuilder: (context, i) {

                    // Gets the order at the current index.
                    final o = orders[i];

                    // Card displays one customer's order.
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Displays customer name and payment status.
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

                                // Custom widget showing payment status.
                                StatusChip(o.paymentStatus),
                              ],
                            ),

                            // Displays mobile, category and boxes purchased.
                            Text(
                              '${o.mobile} • ${o.categoryName} • ${o.boxesPurchased} boxes',
                            ),

                            const SizedBox(height: 6),

                            // Displays total, collected and pending amounts.
                            Text(
                              'Total ${money(o.totalAmount)}  •  '
                              'Collected ${money(o.collectedAmount)}  •  '
                              'Pending ${money(o.pendingAmount)}',
                            ),

                            // Displays payment method and order date.
                            Text(
                              '${o.paymentType} • ${dateTime(o.createdAt)}',
                            ),

                            // Shows description only if it is not empty.
                            if (o.description.isNotEmpty)
                              Text(
                                'Pending note: ${o.description}',
                              ),

                            // Places the update button on the right.
                            Align(
                              alignment: Alignment.centerRight,

                              child: TextButton.icon(

                                // Opens payment update dialog.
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
          );
        },
      ),
    );
  }
}