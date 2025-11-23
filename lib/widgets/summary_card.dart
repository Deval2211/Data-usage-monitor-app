import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String totalLabel;
  final double progress;
  final String cycleLabel;

  const SummaryCard({
    super.key,
    required this.totalLabel,
    required this.progress,
    required this.cycleLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(12),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              totalLabel,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            SizedBox(height: 8),
            Text(
              cycleLabel,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
