import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/hardware_component_entity.dart';
import 'hardware_ui_helper.dart';

class HardwareComponentCard extends StatelessWidget {
  final HardwareComponentEntity component;
  final bool isSelectedForCompare;
  final VoidCallback onTap;
  final VoidCallback onToggleCompare;

  const HardwareComponentCard({
    super.key,
    required this.component,
    required this.isSelectedForCompare,
    required this.onTap,
    required this.onToggleCompare,
  });

  @override
  Widget build(BuildContext context) {
    final summarySpecs = component.listSummary.specs.entries
        .where((e) => e.value != null && e.value.toString().isNotEmpty)
        .take(4)
        .toList();
    final headline = component.listSummary.headlineScore;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelectedForCompare
                ? AppColors.primaryCyan
                : AppColors.borderSubtle,
            width: isSelectedForCompare ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Leading icon / thumbnail
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: component.imagePath != null &&
                          component.imagePath!.startsWith('http')
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.network(
                            component.imagePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              HardwareUiHelper.iconForType(component.typeCode),
                              color: AppColors.primaryCyan,
                              size: 24,
                            ),
                          ),
                        )
                      : Icon(
                          HardwareUiHelper.iconForType(component.typeCode),
                          color: AppColors.primaryCyan,
                          size: 24,
                        ),
                ),
                const SizedBox(width: 12),

                // Title & meta
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (component.manufacturerName != null &&
                              component.manufacturerName!.isNotEmpty)
                            Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              margin: const EdgeInsetsDirectional.only(end: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryCyan.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                component.manufacturerName!.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primaryCyan,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          if (component.releaseYear != null)
                            Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.borderSubtle),
                              ),
                              child: Text(
                                '${component.releaseYear}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        component.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),

                // Compare checkbox
                IconButton(
                  tooltip: 'Compare',
                  onPressed: onToggleCompare,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: Icon(
                    isSelectedForCompare
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: isSelectedForCompare
                        ? AppColors.primaryCyan
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
              ],
            ),

            // 4 key specs chips
            if (summarySpecs.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: summarySpecs.map((entry) {
                  return Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBase,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${HardwareUiHelper.formatSpecKey(entry.key)}: ',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: HardwareUiHelper.formatSpecValue(
                              entry.key,
                              entry.value,
                            ),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            // Mini score bar + store badge
            if (headline != null || component.storeLink != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (headline != null) ...[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                HardwareUiHelper.formatSpecKey(headline.metricKey),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${headline.score.toStringAsFixed(0)}/100',
                                style: TextStyle(
                                  color: HardwareUiHelper.scoreColor(headline.score),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (headline.score / 100).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: AppColors.surfaceElevated,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                HardwareUiHelper.scoreColor(headline.score),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else
                    const Spacer(),
                  if (component.storeLink != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.stateSuccess.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.stateSuccess.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.storefront,
                            size: 12,
                            color: AppColors.stateSuccess,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'In Store',
                            style: TextStyle(
                              color: AppColors.stateSuccess,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
