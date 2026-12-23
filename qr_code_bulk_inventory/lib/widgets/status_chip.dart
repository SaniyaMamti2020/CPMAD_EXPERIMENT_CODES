// Imports Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Creates a reusable widget to display payment status.
class StatusChip extends StatelessWidget {

  // Constructor receives the payment status as an argument.
  const StatusChip(this.status, {super.key});

  // Stores the payment status, such as Paid, Pending or Partial.
  final String status;

  // Builds the payment status widget.
  @override
  Widget build(BuildContext context) {

    // Selects a colour based on the payment status.
    final color = status == 'Paid'
        ? Colors.green             // Green for fully paid orders.
        : status == 'Pending'
            ? Colors.red           // Red for pending payments.
            : Colors.orange;       // Orange for other statuses, such as Partial.

    // Chip displays the payment status inside a small rounded container.
    return Chip(

      // Displays the status text with the selected colour.
      label: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Sets the background colour with 50% opacity.
      backgroundColor: color.withValues(alpha: 0.5),

      // Removes the default border around the Chip.
      side: BorderSide.none,

      // Reduces the default spacing to make the Chip compact.
      visualDensity: VisualDensity.compact,
    );
  }
}