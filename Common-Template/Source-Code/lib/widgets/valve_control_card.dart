import 'package:flutter/material.dart';

import '../models/system_status.dart';
import '../theme/app_theme.dart';
import 'premium_card.dart';
import 'status_badge.dart';

class ValveControlCard extends StatelessWidget {
  const ValveControlCard({
    super.key,
    required this.valveState,
    required this.pressureBar,
    required this.autoShutoffEnabled,
    required this.autoShutoffTriggered,
    required this.onToggleValve,
    required this.onSetValveOpen,
  });

  final ValveState valveState;
  final double pressureBar;
  final bool autoShutoffEnabled;
  final bool autoShutoffTriggered;
  final VoidCallback onToggleValve;
  final ValueChanged<bool> onSetValveOpen;

  @override
  Widget build(BuildContext context) {
    final isOpen = valveState == ValveState.open;
    final statusColor = isOpen ? AppColors.emerald : AppColors.crimson;

    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: isOpen
          ? AppColors.borderLight
          : AppColors.crimson.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.royalBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.valve_rounded,
                  color: AppColors.royalBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Valve Control',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'Main Intake Shutoff',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: isOpen ? 'ON' : 'OFF',
                color: statusColor,
                backgroundColor:
                    isOpen ? AppColors.emeraldSoft : AppColors.crimsonSoft,
              ),
              const SizedBox(width: 6),
              Switch(
                value: isOpen,
                onChanged: onSetValveOpen,
                activeThumbColor: AppColors.emerald,
              ),
            ],
          ),
          if (autoShutoffTriggered && !isOpen) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.crimsonSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.crimson.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 15,
                    color: AppColors.crimson,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Auto-shutoff engaged due to active leak detection',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.crimson,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _InfoPill(
                  label: 'Line Pressure',
                  value: '${pressureBar.toStringAsFixed(1)} bar',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _InfoPill(
                  label: 'Auto-Shutoff',
                  value: autoShutoffEnabled ? 'Armed' : 'Manual',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onToggleValve,
              style: FilledButton.styleFrom(
                backgroundColor:
                    isOpen ? AppColors.navyDark : AppColors.emerald,
              ),
              icon: Icon(
                isOpen ? Icons.power_settings_new_rounded : Icons.water_drop_rounded,
                size: 18,
              ),
              label: Text(isOpen ? 'Turn Valve OFF' : 'Turn Valve ON'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
