import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Monthly data limit'),
            subtitle: Text(
              settings.dailyLimitBytes != null
                  ? '${(settings.dailyLimitBytes! / 1073741824).toStringAsFixed(2)} GB'
                  : 'Not set',
            ),
            trailing: const Icon(Icons.edit),
            onTap: () => _showDataLimitDialog(
              context,
              ref,
              notifier,
              settings.dailyLimitBytes,
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Billing cycle reset day'),
            subtitle: Text('Day ${settings.cycleResetDay} of each month'),
            trailing: const Icon(Icons.edit),
            onTap: () => _showCycleDayDialog(
              context,
              ref,
              notifier,
              settings.cycleResetDay,
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Show notification when disconnected'),
            subtitle: const Text(
              'Display notification when mobile data is off',
            ),
            value: settings.showNotificationWhenDisconnected,
            onChanged: (v) => notifier.setShowNotificationWhenDisconnected(v),
          ),
          SwitchListTile(
            title: const Text('Start monitoring at boot'),
            subtitle: const Text(
              'Automatically start service when device restarts',
            ),
            value: settings.startServiceOnBoot,
            onChanged: (v) => notifier.setStartServiceOnBoot(v),
          ),
        ],
      ),
    );
  }

  void _showDataLimitDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic notifier,
    int? currentLimit,
  ) {
    final controller = TextEditingController(
      text: currentLimit != null
          ? (currentLimit / 1073741824).toStringAsFixed(2)
          : '1.0',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Data Limit'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Limit in GB',
            hintText: '1.0',
            suffixText: 'GB',
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              notifier.setDailyLimit(null);
              Navigator.pop(ctx);
            },
            child: const Text('Remove Limit'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final gb = double.tryParse(controller.text) ?? 1.0;
              final bytes = (gb * 1073741824).toInt();
              notifier.setDailyLimit(bytes);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCycleDayDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic notifier,
    int currentDay,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Billing Cycle Reset Day'),
        content: SizedBox(
          height: 300,
          width: 300,
          child: ListView.builder(
            itemCount: 31,
            itemBuilder: (context, index) {
              final day = index + 1;
              return ListTile(
                title: Text('Day $day'),
                selected: day == currentDay,
                onTap: () {
                  notifier.setCycleResetDay(day);
                  Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
