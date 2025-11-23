import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 2)
class SettingsModel extends HiveObject {
  @HiveField(0)
  int cycleResetDay;

  @HiveField(1)
  int? dailyLimitBytes;

  @HiveField(2)
  bool showNotificationWhenDisconnected;

  @HiveField(3)
  bool startServiceOnBoot;

  SettingsModel({
    this.cycleResetDay = 29,
    this.dailyLimitBytes,
    this.showNotificationWhenDisconnected = true,
    this.startServiceOnBoot = true,
  });
}
