import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {

  const StatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status == 'Paid' ? Colors.green : status == 'Pending' ? Colors.red : Colors.orange;

    return Chip(
      label: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.5),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}