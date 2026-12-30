import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';

Future<void> showNotificationsDialog({
  required BuildContext context,
  required LeakMonitorService service,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final items = service.notifications;

        return AlertDialog(
          title: Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.royalBlue,
              ),
              const SizedBox(width: 10),
              const Expanded(child: Text('Notifications')),
              if (service.unreadNotificationsCount > 0)
                TextButton(
                  onPressed: service.markAllNotificationsRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          content: SizedBox(
            width: 440,
            height: 360,
            child: items.isEmpty
                ? const Center(child: Text('No notifications yet.'))
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final color = switch (item.category) {
                        NotificationCategory.leak => AppColors.crimson,
                        NotificationCategory.offline => AppColors.mutedSlate,
                        NotificationCategory.lowBattery =>
                          const Color(0xFFEAB308),
                      };
                      final icon = switch (item.category) {
                        NotificationCategory.leak => Icons.water_damage_rounded,
                        NotificationCategory.offline =>
                          Icons.sensors_off_rounded,
                        NotificationCategory.lowBattery =>
                          Icons.battery_alert_rounded,
                      };

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => service.markNotificationRead(item.id),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.14),
                          child: Icon(icon, color: color, size: 20),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(item.message),
                        trailing: item.isRead
                            ? null
                            : Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                      );
                    },
                  ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    ),
  );
}
