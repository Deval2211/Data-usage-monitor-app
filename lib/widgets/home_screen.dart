import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/today_cycle_bar_graph.dart';
import '../widgets/settings_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cycle = ref.watch(dataProvider);
    final settings = ref.watch(settingsProvider);
    final total = ref.read(dataProvider.notifier).totalCycleBytes();
    final range = ref.read(dataProvider.notifier).cycleRangeLabel();
    final limit = settings.dailyLimitBytes ?? 1073741824; // 1GB default
    final progress = limit > 0 ? (total / limit).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Usage'),
        actions: [
          IconButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => const SettingsSheet(),
            ),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Simulate data refresh
          await Future.delayed(const Duration(seconds: 1));
          ref.invalidate(dataProvider);
        },
        child: ListView(
          children: [
            SummaryCard(
              totalLabel: _formatBytes(total),
              progress: progress,
              cycleLabel: range,
            ),
            if (cycle != null) TodayCycleBarGraph(buckets: cycle.buckets),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Billing cycle resets on day ${settings.cycleResetDay} of each month.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final notificationController = ref.read(notificationProvider);
          notificationController.startService();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Monitoring service started'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        icon: const Icon(Icons.network_cell),
        label: const Text('Start Monitor'),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1073741824) {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    } else if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '$bytes B';
  }
}
