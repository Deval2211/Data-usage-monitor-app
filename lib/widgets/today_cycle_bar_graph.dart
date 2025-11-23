import 'package:flutter/material.dart';
import '../models/bucket.dart';

class TodayCycleBarGraph extends StatefulWidget {
  final List<Bucket> buckets;
  const TodayCycleBarGraph({super.key, required this.buckets});

  @override
  State<TodayCycleBarGraph> createState() => _TodayCycleBarGraphState();
}

class _TodayCycleBarGraphState extends State<TodayCycleBarGraph>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxBytes = widget.buckets.fold<int>(
      1,
      (p, e) => e.totalBytes > p ? e.totalBytes : p,
    );
    return SizedBox(
      height: 220,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: widget.buckets.map((b) {
            final h = (b.totalBytes / maxBytes) * 160 * _controller.value + 8;
            final isToday = DateTime.now().difference(b.dateStart).inDays == 0;
            return GestureDetector(
              onTap: () => _showDetails(context, b),
              onLongPress: () {},
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 6),
                width: 28,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 250),
                      height: h,
                      decoration: BoxDecoration(
                        color: isToday
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: isToday
                            ? [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ]
                            : [],
                      ),
                    ),
                    SizedBox(height: 6),
                    Text('${b.cycleDay}', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, Bucket b) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Day ${b.cycleDay}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${b.dateStart.toLocal().toIso8601String().split('T').first}',
            ),
            Text('RX: ${b.rxBytes} B'),
            Text('TX: ${b.txBytes} B'),
            Text('Total: ${b.totalBytes} B'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
