import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFFE6E8E7),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: child,
  );
}
