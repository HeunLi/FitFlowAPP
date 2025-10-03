enum ThemeMode {
  light,
  dark,
  system,
}

enum UnitSystem {
  metric,
  imperial,
}

class AppSettings {
  final ThemeMode themeMode;
  final UnitSystem unitSystem;
  final int defaultRestTimerSeconds;
  final bool autoStartNextExercise;
  final bool soundEffectsEnabled;
  final bool workoutRemindersEnabled;
  final bool achievementNotificationsEnabled;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.unitSystem = UnitSystem.metric,
    this.defaultRestTimerSeconds = 60,
    this.autoStartNextExercise = false,
    this.soundEffectsEnabled = true,
    this.workoutRemindersEnabled = true,
    this.achievementNotificationsEnabled = true,
  });

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'unitSystem': unitSystem.name,
      'defaultRestTimerSeconds': defaultRestTimerSeconds,
      'autoStartNextExercise': autoStartNextExercise,
      'soundEffectsEnabled': soundEffectsEnabled,
      'workoutRemindersEnabled': workoutRemindersEnabled,
      'achievementNotificationsEnabled': achievementNotificationsEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      unitSystem: UnitSystem.values.firstWhere(
        (e) => e.name == json['unitSystem'],
        orElse: () => UnitSystem.metric,
      ),
      defaultRestTimerSeconds: json['defaultRestTimerSeconds'] ?? 60,
      autoStartNextExercise: json['autoStartNextExercise'] ?? false,
      soundEffectsEnabled: json['soundEffectsEnabled'] ?? true,
      workoutRemindersEnabled: json['workoutRemindersEnabled'] ?? true,
      achievementNotificationsEnabled: json['achievementNotificationsEnabled'] ?? true,
    );
  }

  // CopyWith method
  AppSettings copyWith({
    ThemeMode? themeMode,
    UnitSystem? unitSystem,
    int? defaultRestTimerSeconds,
    bool? autoStartNextExercise,
    bool? soundEffectsEnabled,
    bool? workoutRemindersEnabled,
    bool? achievementNotificationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      unitSystem: unitSystem ?? this.unitSystem,
      defaultRestTimerSeconds: defaultRestTimerSeconds ?? this.defaultRestTimerSeconds,
      autoStartNextExercise: autoStartNextExercise ?? this.autoStartNextExercise,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      workoutRemindersEnabled: workoutRemindersEnabled ?? this.workoutRemindersEnabled,
      achievementNotificationsEnabled: achievementNotificationsEnabled ?? this.achievementNotificationsEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.unitSystem == unitSystem &&
        other.defaultRestTimerSeconds == defaultRestTimerSeconds &&
        other.autoStartNextExercise == autoStartNextExercise &&
        other.soundEffectsEnabled == soundEffectsEnabled &&
        other.workoutRemindersEnabled == workoutRemindersEnabled &&
        other.achievementNotificationsEnabled == achievementNotificationsEnabled;
  }

  @override
  int get hashCode {
    return Object.hash(
      themeMode,
      unitSystem,
      defaultRestTimerSeconds,
      autoStartNextExercise,
      soundEffectsEnabled,
      workoutRemindersEnabled,
      achievementNotificationsEnabled,
    );
  }
}
