import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final permissionsProvider = Provider((ref) => PermissionsProvider());

class PermissionsProvider {
  static const _channel = MethodChannel(
    'com.example.data_usage_monitor/network_stats',
  );

  bool _usageAccess = false;
  bool get usageAccess => _usageAccess;

  Future<bool> checkUsageAccess() async {
    try {
      final result = await _channel.invokeMethod('checkUsageAccess');
      _usageAccess = result ?? false;
      return _usageAccess;
    } catch (e) {
      _usageAccess = false;
      return false;
    }
  }

  Future<void> checkPermissions() async {
    // Check usage access via platform channel
    await checkUsageAccess();
  }

  Future<void> openUsageSettings() async {
    try {
      await _channel.invokeMethod('requestUsageAccess');
    } catch (e) {
      // Handle error silently
    }
  }
}
