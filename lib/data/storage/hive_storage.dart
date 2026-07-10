import 'package:hive_flutter/hive_flutter.dart';

class HiveStorage {
  static const String ticketsBoxName = 'tickets_box';
  static const String settingsBoxName = 'settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(ticketsBoxName);
    await Hive.openBox<Map>(settingsBoxName);
  }
}
