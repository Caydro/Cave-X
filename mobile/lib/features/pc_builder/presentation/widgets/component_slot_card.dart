import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/builder_component_entity.dart';

class ComponentSlotCard extends StatelessWidget {
  final int slotIndex;
  final String slotKey;
  final String slotTitle;
  final IconData slotIcon;
  final bool isRequired;
  final BuilderComponentEntity? component;
  final VoidCallback onTapSelect;
  final VoidCallback? onRemove;

  const ComponentSlotCard({
    super.key,
    required this.slotIndex,
    required this.slotKey,
    required this.slotTitle,
    required this.slotIcon,
    this.isRequired = true,
    this.component,
    required this.onTapSelect,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = component != null;

    if (isSelected) {
      // Populated Slot Card
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Top Slot Number & Title Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$slotIndex',
                        style: const TextStyle(
                          color: AppColors.primaryCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      slotTitle.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.stateSuccess, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _extractQuickSpec(component!),
                      style: const TextStyle(
                        color: AppColors.stateSuccess,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Middle Product Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: AppColors.surfaceBase,
                    child: component!.primaryImage != null
                        ? Image.network(
                            component!.primaryImage!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(slotIcon, color: AppColors.textSecondary),
                          )
                        : Icon(slotIcon, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        component!.nameEn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _extractSubtitle(component!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${component!.priceInEgp.toStringAsFixed(0)} EGP',
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: onTapSelect,
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Change',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (onRemove != null)
                                InkWell(
                                  onTap: onRemove,
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.close,
                                      color: AppColors.textSecondary,
                                      size: 14,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Empty Slot Card
    return InkWell(
      onTap: onTapSelect,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle.withValues(alpha: 0.3)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Top Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceCard,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$slotIndex',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      slotTitle.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isRequired
                        ? AppColors.secondaryOrange.withValues(alpha: 0.15)
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isRequired ? 'REQUIRED' : 'RECOMMENDED',
                    style: TextStyle(
                      color: isRequired ? AppColors.secondaryOrange : AppColors.textSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Action Row
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(slotIcon, color: AppColors.primaryCyan, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+ Select $slotTitle',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Tap to browse verified components',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _extractQuickSpec(BuilderComponentEntity c) {
    final socket = c.getAttribute('socket');
    if (socket != null) return '$socket Socket';
    final ramType = c.getAttribute('ram_type');
    if (ramType != null) return '$ramType Architecture';
    final wattage = c.getAttribute('wattage');
    if (wattage != null) return '${wattage}W Certified';
    final vram = c.getAttribute('vram_gb');
    if (vram != null) return '${vram}GB VRAM';
    return 'Cleared';
  }

  String _extractSubtitle(BuilderComponentEntity c) {
    final List<String> parts = [];
    if (c.brandName != null) parts.add(c.brandName!);
    final tdp = c.getAttribute('tdp_watts');
    if (tdp != null) parts.add('${tdp}W TDP');
    final speed = c.getAttribute('speed_mhz');
    if (speed != null) parts.add('${speed}MHz');
    final len = c.getAttribute('length_mm');
    if (len != null) parts.add('${len}mm');
    if (parts.isEmpty) parts.add(c.categoryName);
    return parts.join(' · ');
  }
}
