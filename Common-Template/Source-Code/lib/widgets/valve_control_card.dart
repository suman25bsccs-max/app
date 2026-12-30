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
    required this.onToggleValve,
  });

  final ValveState valveState;
  final double pressureBar;
  final bool autoShutoffEnabled;
  final VoidCallback onToggleValve;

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
                      'Valve Status',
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
                label: isOpen ? 'OPEN' : 'CLOSED',
                color: statusColor,
                backgroundColor:
                    isOpen ? AppColors.emeraldSoft : AppColors.crimsonSoft,
              ),
            ],
          ),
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
                isOpen ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
                size: 18,
              ),
              label: Text(isOpen ? 'Close Main Valve' : 'Open Main Valve'),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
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
