import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import 'smart_builder_ui_helper.dart';

class WattageHeadroomBar extends StatelessWidget {
  final int estimatedWattage;
  final int recommendedPsuWattage;
  final int? psuWattage;
  final double? headroomPct;
  final String status;

  const WattageHeadroomBar({
    super.key,
    required this.estimatedWattage,
    required this.recommendedPsuWattage,
    this.psuWattage,
    this.headroomPct,
    this.status = 'unknown',
  });

  @override
  Widget build(BuildContext context) {
    final maxWatts = (psuWattage ?? recommendedPsuWattage).clamp(1, 3000);
    final ratio =
        estimatedWattage > 0 ? (estimatedWattage / maxWatts).clamp(0.0, 1.0) : 0.0;
    final barColor = status == 'unknown'
        ? (ratio > 0.85 ? AppColors.stateWarning : AppColors.primaryCyan)
        : SmartBuilderUiHelper.statusColor(status);

    return Semantics(
      label: 'Estimated Power Draw',
      value: '$estimatedWattage watts out of $maxWatts watts',
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bolt, color: AppColors.primaryCyan, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Estimated Power Draw',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${estimatedWattage}W',
                  style: TextStyle(
                    color: barColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AppColors.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  psuWattage != null
                      ? 'PSU Capacity: ${psuWattage}W'
                      : 'Recommended PSU: ${recommendedPsuWattage}W',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                if (headroomPct != null)
                  Text(
                    'Headroom: ${headroomPct!.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: barColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
