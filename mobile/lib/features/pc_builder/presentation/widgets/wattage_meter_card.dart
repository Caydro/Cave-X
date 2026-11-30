import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/compatibility_entity.dart';

class WattageMeterCard extends StatelessWidget {
  final CompatibilityResultEntity? compatibility;
  final int populatedCount;
  final double totalPriceInEgp;

  const WattageMeterCard({
    super.key,
    required this.compatibility,
    required this.populatedCount,
    required this.totalPriceInEgp,
  });

  @override
  Widget build(BuildContext context) {
    final isCompatible = compatibility?.isCompatible ?? true;
    final totalTdp = compatibility?.totalTdpWatts ?? 0;
    final recommendedPsu = compatibility?.recommendedPsuWatts ?? 650;
    final loadPercentage = compatibility?.psuLoadPercentage ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompatible
              ? AppColors.primaryCyan.withValues(alpha: 0.2)
              : AppColors.stateError.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: (isCompatible ? AppColors.primaryCyan : AppColors.stateError).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Configurator Title & Engine Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.tune, color: AppColors.primaryCyan, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Cave X Rig Configurator',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.stateSuccess,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.stateSuccess.withValues(alpha: 0.8),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'ENGINE ACTIVE',
                      style: TextStyle(
                        color: AppColors.stateSuccess,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Diagnostic Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCompatible
                  ? AppColors.surfaceBase.withValues(alpha: 0.8)
                  : AppColors.stateError.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isCompatible
                    ? AppColors.stateSuccess.withValues(alpha: 0.3)
                    : AppColors.stateError.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isCompatible ? Icons.verified : Icons.warning_amber_rounded,
                  color: isCompatible ? AppColors.stateSuccess : AppColors.stateError,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isCompatible
                        ? '100% Compatible · Zero Bottlenecks Detected'
                        : 'Compatibility Conflict Detected · Action Required',
                    style: TextStyle(
                      color: isCompatible ? AppColors.textPrimary : AppColors.stateError,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Power & Live Cost Grid
          Row(
            children: [
              // TDP & Wattage Bar
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ESTIMATED TDP',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '$loadPercentage% Load',
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${totalTdp}W',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ ${recommendedPsu}W',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (loadPercentage / 100.0).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceBase,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            loadPercentage > 90 ? AppColors.stateError : AppColors.primaryCyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Total Cost Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CONFIG TOTAL',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${totalPriceInEgp.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          color: AppColors.primaryCyan,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$populatedCount of 8 slots populated',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
