import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/leak_alert_banner.dart';
import '../widgets/notifications_dialog.dart';
import '../widgets/top_header_bar.dart';
import 'alerts_screen.dart';
import 'analytics_screen.dart';
import 'blueprint_screen.dart';
import 'dashboard_screen.dart';
import 'sensors_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  NavSection _selectedSection = NavSection.dashboard;
  StreamSubscription<AppNotification>? _notificationSub;

  LeakMonitorService get _service => widget.service;

  @override
  void initState() {
    super.initState();
    _notificationSub = _service.onNewNotification.listen((notification) {
      if (!mounted) return;
      final color = switch (notification.category) {
        NotificationCategory.leak => AppColors.crimson,
        NotificationCategory.offline => AppColors.mutedSlate,
        NotificationCategory.lowBattery => const Color(0xFFEAB308),
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: color,
            content: Text('${notification.title} — ${notification.message}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    super.dispose();
  }

  void _selectSection(NavSection section, {bool closeDrawer = false}) {
    setState(() => _selectedSection = section);
    if (closeDrawer) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final metrics = _service.metrics;
        final activeAlertsCount = _service.activeAlerts.length;

        final screens = [
          DashboardScreen(
            service: _service,
            onNavigateToBlueprint: () => _selectSection(NavSection.blueprint),
            onNavigateToAlerts: () => _selectSection(NavSection.alerts),
          ),
          BlueprintScreen(service: _service),
          SensorsScreen(service: _service),
          AlertsScreen(service: _service),
          AnalyticsScreen(service: _service),
          SettingsScreen(service: _service),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;

            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              drawer: isDesktop
                  ? null
                  : Drawer(
                      backgroundColor: AppColors.navyDark,
                      child: AppSidebar(
                        selectedSection: _selectedSection,
                        activeAlertsCount: activeAlertsCount,
                        onSelectSection: (section) =>
                            _selectSection(section, closeDrawer: true),
                      ),
                    ),
              body: SafeArea(
                child: Row(
                  children: [
                    if (isDesktop)
                      AppSidebar(
                        selectedSection: _selectedSection,
                        activeAlertsCount: activeAlertsCount,
                        onSelectSection: _selectSection,
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          TopHeaderBar(
                            title: _selectedSection.label,
                            subtitle: _selectedSection.subtitle,
                            leakCount: metrics.detectedLeaks,
                            unreadNotifications:
                                _service.unreadNotificationsCount,
                            isCompact: !isDesktop,
                            onMenuPressed: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                            onAlertsPressed: () =>
                                _selectSection(NavSection.alerts),
                            onNotificationsPressed: () =>
                                showNotificationsDialog(
                              context: context,
                              service: _service,
                            ),
                          ),
                          LeakAlertBanner(
                            leakingSensors: _service.sensors
                                .where((s) => s.hasLeak)
                                .toList(growable: false),
                            onInspectFloor: (floor) {
                              _service.selectFloor(floor);
                              _selectSection(NavSection.blueprint);
                            },
                            onResolveSensor: _service.toggleSensorLeak,
                          ),
                          Expanded(
                            child: IndexedStack(
                              index: _selectedSection.index,
                              children: screens,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
