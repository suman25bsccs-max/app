import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'status_badge.dart';

class TopHeaderBar extends StatelessWidget {
  const TopHeaderBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leakCount,
    required this.unreadNotifications,
    required this.isCompact,
    this.onMenuPressed,
    this.onAlertsPressed,
    this.onNotificationsPressed,
  });

  final String title;
  final String subtitle;
  final int leakCount;
  final int unreadNotifications;
  final bool isCompact;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onAlertsPressed;
  final VoidCallback? onNotificationsPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? AppSpacing.md : AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outline),
        ),
      ),
      child: Row(
        children: [
          if (isCompact && onMenuPressed != null) ...[
            IconButton(
              onPressed: onMenuPressed,
              icon: const Icon(Icons.menu_rounded),
              color: scheme.onSurface,
              tooltip: 'Open navigation menu',
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (leakCount > 0)
            InkWell(
              onTap: onAlertsPressed,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: StatusBadge(
                label: '$leakCount Active Leak${leakCount > 1 ? 's' : ''}',
                color: AppColors.crimson,
                backgroundColor: AppColors.crimsonSoft,
                icon: Icons.warning_amber_rounded,
              ),
            )
          else
            const StatusBadge(
              label: 'All Zones Secure',
              color: AppColors.emerald,
              backgroundColor: AppColors.emeraldSoft,
              icon: Icons.verified_user_rounded,
            ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotificationsPressed,
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text('$unreadNotifications'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
