import 'package:ticket_app/domain/models/business_settings.dart';

abstract class SettingsRepository {
  Future<BusinessSettings> getSettings();
  Future<void> saveSettings(BusinessSettings settings);
}
