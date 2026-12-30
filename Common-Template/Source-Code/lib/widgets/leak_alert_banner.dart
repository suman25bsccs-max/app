import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../theme/app_theme.dart';

class LeakAlertBanner extends StatefulWidget {
  const LeakAlertBanner({
    super.key,
    required this.leakingSensors,
    required this.onInspectFloor,
    required this.onResolveSensor,
  });

  final List<WaterSensor> leakingSensors;
  final ValueChanged<int> onInspectFloor;
  final ValueChanged<String> onResolveSensor;

  @override
  State<LeakAlertBanner> createState() => _LeakAlertBannerState();
}

class _LeakAlertBannerState extends State<LeakAlertBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasLeak = widget.leakingSensors.isNotEmpty;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        axisAlignment: -1,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: !hasLeak
          ? const SizedBox.shrink()
          : AnimatedBuilder(
              key: ValueKey(widget.leakingSensors.first.id),
              animation: _pulseAnimation,
              builder: (context, _) {
                final primary = widget.leakingSensors.first;
                final extraCount = widget.leakingSensors.length - 1;

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.crimsonSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.crimson
                          .withValues(alpha: _pulseAnimation.value),
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.crimson
                            .withValues(alpha: 0.18 * _pulseAnimation.value),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 620;
                      final details = Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.crimson.withValues(
                                alpha: 0.15 + 0.1 * _pulseAnimation.value,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.crimson,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  extraCount > 0
                                      ? 'INSTANT LEAK ALERT (+$extraCount more)'
                                      : 'INSTANT LEAK ALERT',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: AppColors.crimson,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${primary.name} (${primary.id}) • ${primary.room} • Floor ${primary.floor}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.slateText,
                                  ),
                                ),
                                Text(
                                  'Moisture ${primary.moistureLevel}% • Flow ${primary.flowRateLpm} L/min',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.bodySlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );

                      final actions = Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                widget.onInspectFloor(primary.floor),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.crimson,
                              side: BorderSide(
                                color: AppColors.crimson.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            icon: const Icon(Icons.layers_rounded, size: 16),
                            label: Text('Floor ${primary.floor}'),
                          ),
                          FilledButton.icon(
                            onPressed: () =>
                                widget.onResolveSensor(primary.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.crimson,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: const Text('Clear Leak'),
                          ),
                        ],
                      );

                      if (isCompact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            details,
                            const SizedBox(height: 10),
                            actions,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: details),
                          const SizedBox(width: AppSpacing.md),
                          actions,
                        ],
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
