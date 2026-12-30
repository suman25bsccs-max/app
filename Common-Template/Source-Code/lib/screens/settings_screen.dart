import 'package:flutter/material.dart';

import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark Mode'),
                  subtitle: const Text(
                    'Switch between dark navy and light ice dashboard themes.',
                  ),
                  value: service.isDarkMode,
                  onChanged: service.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Automation & Protection',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto-Shutoff Main Valve'),
                  subtitle: const Text(
                    'Automatically close the main water valve when a critical leak is detected.',
                  ),
                  value: service.autoShutoffEnabled,
                  onChanged: service.setAutoShutoff,
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Instant Push Alerts'),
                  subtitle: const Text(
                    'Send immediate mobile notifications for moisture spikes.',
                  ),
                  value: service.pushNotificationsEnabled,
                  onChanged: service.setPushNotifications,
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Audible Hub Siren'),
                  subtitle: const Text(
                    'Trigger 85dB local alarm on the gateway hub during active leaks.',
                  ),
                  value: service.soundAlarmEnabled,
                  onChanged: service.setSoundAlarm,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Local Storage & Demo Data',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Sensor placements and settings are saved locally. Reset to restore initial 3-floor defaults.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: service.resetDemoData,
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Reset Data'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
