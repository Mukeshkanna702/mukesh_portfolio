import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'screens/splash_screen.dart';

class MukeshPortfolioApp extends StatelessWidget {
  const MukeshPortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Mukesh Kanna G | Flutter Developer',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          darkTheme: AppTheme.darkTheme,
          theme: AppTheme.lightTheme,
          builder: (context, child) => ResponsiveBreakpoints.builder(
            child: child!,
            breakpoints: [
              const Breakpoint(start: 0, end: 480, name: MOBILE),
              const Breakpoint(start: 481, end: 768, name: 'MOBILE_LARGE'),
              const Breakpoint(start: 769, end: 1024, name: TABLET),
              const Breakpoint(start: 1025, end: 1440, name: DESKTOP),
              const Breakpoint(start: 1441, end: 1920, name: '4K'),
              const Breakpoint(start: 1921, end: double.infinity, name: '8K'),
            ],
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
