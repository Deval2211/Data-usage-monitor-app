import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_model.dart';
import '../services/db_service.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsModel>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<SettingsModel> {
  @override
  SettingsModel build() {
    return DBService.getSettings();
  }

  void setCycleResetDay(int day) {
    state.cycleResetDay = day;
    DBService.saveSettings(state);
    state = state;
  }

  void setDailyLimit(int? bytes) {
    state.dailyLimitBytes = bytes;
    DBService.saveSettings(state);
    state = state;
  }

  void setShowNotificationWhenDisconnected(bool v) {
    state.showNotificationWhenDisconnected = v;
    DBService.saveSettings(state);
    state = state;
  }

  void setStartServiceOnBoot(bool v) {
    state.startServiceOnBoot = v;
    DBService.saveSettings(state);
    state = state;
  }
}
