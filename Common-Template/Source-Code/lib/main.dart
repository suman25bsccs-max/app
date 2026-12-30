import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/leak_monitor_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LeakAlertApp());
}

class LeakAlertApp extends StatefulWidget {
  const LeakAlertApp({super.key});

  @override
  State<LeakAlertApp> createState() => _LeakAlertAppState();
}

class _LeakAlertAppState extends State<LeakAlertApp> {
  final LeakMonitorService _service = LeakMonitorService();

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        return MaterialApp(
          title: 'LeakAlert',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _service.themeMode,
          home: SplashScreen(service: _service),
        );
      },
    );
  }
}
