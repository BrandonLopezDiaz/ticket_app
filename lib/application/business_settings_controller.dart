import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/repositories/settings_repository.dart';

class BusinessSettingsController
    extends StateNotifier<AsyncValue<BusinessSettings>> {
  BusinessSettingsController(this._repository)
    : super(const AsyncValue.loading()) {
    loadSettings();
  }

  final SettingsRepository _repository;

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getSettings());
  }

  Future<void> saveSettings(BusinessSettings settings) async {
    await _repository.saveSettings(settings);
    state = AsyncValue.data(settings);
  }
}
