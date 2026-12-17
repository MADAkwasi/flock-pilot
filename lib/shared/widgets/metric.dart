import 'package:flutter/material.dart';

class Metric extends StatelessWidget {
  const Metric({
    required this.label,
    required this.value,
    this.isReversed = false,
    this.color,
    super.key,
  });
  final String label;
  final String value;
  final Color? color;
  final bool isReversed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    verticalDirection: isReversed
        ? VerticalDirection.up
        : VerticalDirection.down,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(fontWeight: FontWeight.bold, color: color),
      ),
    ],
  );
}
