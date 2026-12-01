import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import 'smart_builder_ui_helper.dart';

class SmartSlotCard extends StatelessWidget {
  final SmartSlotMeta slot;
  final HardwareComponentEntity? selectedPart;
  final VoidCallback onTapSelect;
  final VoidCallback? onRemove;

  const SmartSlotCard({
    super.key,
    required this.slot,
    this.selectedPart,
    required this.onTapSelect,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedPart != null;

    return InkWell(
      onTap: onTapSelect,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryCyan.withAlpha(110)
                : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryCyan.withAlpha(28)
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                slot.icon,
                color: isSelected
                    ? AppColors.primaryCyan
                    : AppColors.textSecondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        slot.title,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (slot.required && !isSelected) ...[
                        const SizedBox(width: 6),
                        const Text(
                          'REQUIRED',
                          style: TextStyle(
                            color: AppColors.secondaryOrange,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isSelected
                        ? selectedPart!.displayName
                        : 'Tap to choose compatible part',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (isSelected && selectedPart!.msrpUsdCents != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      SmartBuilderUiHelper.formatUsdCents(
                        selectedPart!.msrpUsdCents,
                      ),
                      style: const TextStyle(
                        color: AppColors.primaryCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected && onRemove != null)
              IconButton(
                tooltip: 'Remove part',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
              )
            else
              const Icon(
                Icons.add_circle_outline,
                color: AppColors.primaryCyan,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
