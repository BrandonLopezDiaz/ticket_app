import 'package:hive/hive.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/repositories/settings_repository.dart';

class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._box);

  static const String _settingsKey = 'business_settings';
  final Box<Map> _box;

  @override
  Future<BusinessSettings> getSettings() async {
    final raw = _box.get(_settingsKey);
    if (raw == null) {
      return BusinessSettings.defaults();
    }
    return BusinessSettings.fromMap(raw.cast<dynamic, dynamic>());
  }

  @override
  Future<void> saveSettings(BusinessSettings settings) async {
    await _box.put(_settingsKey, settings.toMap());
  }
}
