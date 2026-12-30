import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum NavSection {
  dashboard(
    label: 'Dashboard',
    subtitle: 'Real-time IoT water protection overview',
    icon: Icons.dashboard_rounded,
  ),
  blueprint(
    label: 'House Blueprint',
    subtitle: 'Interactive 3-floor plumbing & sensor map',
    icon: Icons.layers_rounded,
  ),
  sensors(
    label: 'Sensors',
    subtitle: 'Connected moisture & flow sensor nodes',
    icon: Icons.sensors_rounded,
  ),
  alerts(
    label: 'Alerts',
    subtitle: 'Leak incidents & system notifications',
    icon: Icons.notifications_active_rounded,
  ),
  analytics(
    label: 'Analytics',
    subtitle: 'Water consumption & flow trends',
    icon: Icons.analytics_rounded,
  ),
  settings(
    label: 'Settings',
    subtitle: 'Automation, valve & notification rules',
    icon: Icons.settings_rounded,
  );

  const NavSection({
    required this.label,
    required this.subtitle,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final IconData icon;
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selectedSection,
    required this.activeAlertsCount,
    required this.onSelectSection,
  });

  final NavSection selectedSection;
  final int activeAlertsCount;
  final ValueChanged<NavSection> onSelectSection;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: AppColors.navyDark,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.royalBlue, AppColors.skyBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.pureWhite,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LeakAlert',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.pureWhite,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'IoT Water Guard',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(
              color: AppColors.pureWhite.withValues(alpha: 0.08),
              height: 1,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: NavSection.values.map((section) {
                  final isSelected = section == selectedSection;
                  final showAlertBadge =
                      section == NavSection.alerts && activeAlertsCount > 0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: isSelected
                          ? AppColors.royalBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => onSelectSection(section),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                section.icon,
                                size: 20,
                                color: isSelected
                                    ? AppColors.pureWhite
                                    : const Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  section.label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.pureWhite
                                        : const Color(0xFFCBD5E1),
                                  ),
                                ),
                              ),
                              if (showAlertBadge)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.crimson,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.pill),
                                  ),
                                  child: Text(
                                    '$activeAlertsCount',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.pureWhite,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.navySurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.pureWhite.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.emerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hub Gateway Online',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.pureWhite,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '3 Floors • LoRaWAN Mesh',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
