import 'package:flutter/material.dart' hide ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/settings_model.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader(context, 'Appearance'),
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('Theme'),
            subtitle: Text(_getThemeModeLabel(settings.themeMode)),
            onTap: () => _showThemeDialog(context, settings.themeMode, settingsNotifier),
          ),
          const Divider(height: 1),

          // Units Section
          _buildSectionHeader(context, 'Units'),
          SwitchListTile(
            secondary: const Icon(Icons.straighten),
            title: const Text('Weight Unit'),
            subtitle: Text(settings.unitSystem == UnitSystem.metric ? 'Kilograms (kg)' : 'Pounds (lbs)'),
            value: settings.unitSystem == UnitSystem.imperial,
            onChanged: (value) {
              settingsNotifier.setUnitSystem(
                value ? UnitSystem.imperial : UnitSystem.metric,
              );
            },
          ),
          const Divider(height: 1),

          // Workout Section
          _buildSectionHeader(context, 'Workout'),
          ListTile(
            leading: const Icon(Icons.timer),
            title: const Text('Default Rest Timer'),
            subtitle: Text('${settings.defaultRestTimerSeconds} seconds'),
            onTap: () => _showRestTimerDialog(context, settings.defaultRestTimerSeconds, settingsNotifier),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.play_arrow),
            title: const Text('Auto-start Next Exercise'),
            subtitle: const Text('Automatically begin next exercise after rest'),
            value: settings.autoStartNextExercise,
            onChanged: settingsNotifier.setAutoStartNextExercise,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text('Sound Effects'),
            subtitle: const Text('Play sounds during workouts'),
            value: settings.soundEffectsEnabled,
            onChanged: settingsNotifier.setSoundEffects,
          ),
          const Divider(height: 1),

          // Notifications Section
          _buildSectionHeader(context, 'Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Workout Reminders'),
            subtitle: const Text('Get reminded to work out'),
            value: settings.workoutRemindersEnabled,
            onChanged: settingsNotifier.setWorkoutReminders,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.emoji_events),
            title: const Text('Achievement Notifications'),
            subtitle: const Text('Celebrate your milestones'),
            value: settings.achievementNotificationsEnabled,
            onChanged: settingsNotifier.setAchievementNotifications,
          ),
          const Divider(height: 1),

          // Reset Section
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: OutlinedButton.icon(
              onPressed: () => _showResetDialog(context, settingsNotifier),
              icon: const Icon(Icons.restore),
              label: const Text('Reset to Defaults'),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void _showThemeDialog(BuildContext context, ThemeMode current, SettingsNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  notifier.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  notifier.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System Default'),
              value: ThemeMode.system,
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  notifier.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRestTimerDialog(BuildContext context, int current, SettingsNotifier notifier) {
    int selectedSeconds = current;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Default Rest Timer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$selectedSeconds seconds',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Slider(
                value: selectedSeconds.toDouble(),
                min: 15,
                max: 300,
                divisions: 57,
                label: '$selectedSeconds s',
                onChanged: (value) {
                  setState(() {
                    selectedSeconds = value.toInt();
                  });
                },
              ),
              const Text('15s - 300s (5 minutes)'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                notifier.setDefaultRestTimer(selectedSeconds);
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, SettingsNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to their default values?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              notifier.resetToDefaults();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
