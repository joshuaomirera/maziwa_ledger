import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/models/app_settings.dart';
import 'package:maziwa_ledger/services/database_service.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<AppSettings?>>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<AsyncValue<AppSettings?>> {
  SettingsNotifier() : super(const AsyncValue.loading()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await DatabaseService.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    try {
      await DatabaseService.updateSettings(settings);
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}