class AppConstants {
  static const String appName = 'FitFlow';
  static const String appVersion = '1.0.0';

  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  static const double defaultBorderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 20.0;

  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
}

class DatabaseConstants {
  static const String localDatabaseName = 'fitflow_local.db';
  static const int databaseVersion = 1;

  static const String usersCollection = 'users';
  static const String workoutsCollection = 'workouts';
  static const String exercisesCollection = 'exercises';
  static const String workoutSessionsCollection = 'workout_sessions';
  static const String nutritionLogsCollection = 'nutrition_logs';
  static const String progressLogsCollection = 'progress_logs';
}

class PreferencesKeys {
  static const String isFirstLaunch = 'is_first_launch';
  static const String userId = 'user_id';
  static const String userTheme = 'user_theme';
  static const String isOfflineMode = 'is_offline_mode';
  static const String lastSyncTime = 'last_sync_time';
}

class RouteNames {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String workout = '/workout';
  static const String workoutSession = '/workout-session';
  static const String progress = '/progress';
  static const String nutrition = '/nutrition';
  static const String settings = '/settings';
}