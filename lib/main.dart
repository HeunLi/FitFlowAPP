import 'package:flutter/material.dart' hide ThemeMode;
import 'package:flutter/material.dart' as material show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/local_storage_service.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen.dart';
import 'providers/settings_provider.dart';
import 'models/settings_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await LocalStorageService().initialize();
  await AuthService().initialize();

  runApp(
    const ProviderScope(
      child: FitFlowApp(),
    ),
  );
}

class FitFlowApp extends ConsumerWidget {
  const FitFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    // Convert our ThemeMode to Flutter's ThemeMode
    material.ThemeMode flutterThemeMode;
    switch (settings.themeMode) {
      case ThemeMode.light:
        flutterThemeMode = material.ThemeMode.light;
        break;
      case ThemeMode.dark:
        flutterThemeMode = material.ThemeMode.dark;
        break;
      case ThemeMode.system:
        flutterThemeMode = material.ThemeMode.system;
        break;
    }

    return MaterialApp(
      title: 'FitFlow',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007AFF)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF007AFF),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: flutterThemeMode,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
