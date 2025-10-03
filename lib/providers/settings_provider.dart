import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_model.dart';
import '../services/local_storage_service.dart';

// Provider for LocalStorageService
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final LocalStorageService _storageService;

  SettingsNotifier(this._storageService) : super(const AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final data = await _storageService.readData('settings');
      if (data != null) {
        state = AppSettings.fromJson(data);
      }
    } catch (e) {
      // Use default settings if loading fails
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      await _storageService.writeData('settings', state.toJson());
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  // Theme settings
  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveSettings();
  }

  // Unit settings
  Future<void> setUnitSystem(UnitSystem system) async {
    state = state.copyWith(unitSystem: system);
    await _saveSettings();
  }

  // Workout settings
  Future<void> setDefaultRestTimer(int seconds) async {
    if (seconds >= 15 && seconds <= 300) {
      state = state.copyWith(defaultRestTimerSeconds: seconds);
      await _saveSettings();
    }
  }

  Future<void> setAutoStartNextExercise(bool enabled) async {
    state = state.copyWith(autoStartNextExercise: enabled);
    await _saveSettings();
  }

  Future<void> setSoundEffects(bool enabled) async {
    state = state.copyWith(soundEffectsEnabled: enabled);
    await _saveSettings();
  }

  // Notification settings
  Future<void> setWorkoutReminders(bool enabled) async {
    state = state.copyWith(workoutRemindersEnabled: enabled);
    await _saveSettings();
  }

  Future<void> setAchievementNotifications(bool enabled) async {
    state = state.copyWith(achievementNotificationsEnabled: enabled);
    await _saveSettings();
  }

  // Reset to defaults
  Future<void> resetToDefaults() async {
    state = const AppSettings();
    await _saveSettings();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final storageService = ref.watch(localStorageServiceProvider);
  return SettingsNotifier(storageService);
});
