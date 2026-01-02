import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'services/theme_service.dart';

final themeNotifier = ValueNotifier<String>('Indigo');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final settingsService = SettingsService();
  final notificationService = NotificationService();
  await notificationService.init();
  
  final theme = await settingsService.getThemePalette();
  themeNotifier.value = theme;

  final showOnboarding = await settingsService.isFirstRun();

  runApp(PostureCareApp(showOnboarding: showOnboarding));
}

class PostureCareApp extends StatelessWidget {
  final bool showOnboarding;
  const PostureCareApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return MaterialApp(
          title: 'PostureCare',
          debugShowCheckedModeBanner: false,
          theme: ThemeService.getTheme(currentTheme),
          home: showOnboarding ? const OnboardingScreen() : const DashboardScreen(),
        );
      },
    );
  }
}
