import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

final notificationProvider = Provider((ref) => NotificationController());

class NotificationController {
  static const _channel = MethodChannel(
    'com.example.data_usage_monitor/network_stats',
  );

  Future<void> startService() async {
    try {
      await _channel.invokeMethod('startForegroundService');
    } catch (e) {
      // ignore: avoid_print
      print('startService error: $e');
    }
  }

  Future<void> stopService() async {
    try {
      await _channel.invokeMethod('stopForegroundService');
    } catch (e) {
      // ignore: avoid_print
      print('stopService error: $e');
    }
  }
}
