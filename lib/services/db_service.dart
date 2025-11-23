import 'package:hive_flutter/hive_flutter.dart';
import '../models/bucket.dart';
import '../models/cycle.dart';
import '../models/settings_model.dart';

class DBService {
  static const String settingsBox = 'settings';
  static const String cyclesBox = 'cycles';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(BucketAdapter());
    Hive.registerAdapter(CycleAdapter());
    Hive.registerAdapter(SettingsModelAdapter());
    await Hive.openBox<SettingsModel>(settingsBox);
    await Hive.openBox<Cycle>(cyclesBox);
  }

  static SettingsModel getSettings() {
    final box = Hive.box<SettingsModel>(settingsBox);
    if (box.isEmpty) {
      final s = SettingsModel();
      box.put('default', s);
      return s;
    }
    return box.get('default')!;
  }

  static Future<void> saveSettings(SettingsModel s) async {
    final box = Hive.box<SettingsModel>(settingsBox);
    await box.put('default', s);
  }

  static Cycle? getCurrentCycle() {
    final box = Hive.box<Cycle>(cyclesBox);
    if (box.isEmpty) return null;
    return box.get('current');
  }

  static Future<void> saveCurrentCycle(Cycle c) async {
    final box = Hive.box<Cycle>(cyclesBox);
    await box.put('current', c);
  }
}
