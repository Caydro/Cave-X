import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/builder_cubit.dart';
import '../cubit/builder_state.dart';
import '../widgets/compatibility_checks_sheet.dart';
import '../widgets/component_picker_dialog.dart';
import '../widgets/component_slot_card.dart';
import '../widgets/wattage_meter_card.dart';

class PcBuilderScreen extends StatelessWidget {
  const PcBuilderScreen({super.key});

  static final List<({
    String key,
    String title,
    IconData icon,
    bool required,
  })> _slotDefinitions = [
    (key: 'cpu', title: 'Processor (CPU)', icon: Icons.memory, required: true),
    (key: 'motherboard', title: 'Motherboard', icon: Icons.developer_board, required: true),
    (key: 'ram', title: 'Memory (RAM)', icon: Icons.storage, required: true),
    (key: 'gpu', title: 'Video Card (GPU)', icon: Icons.videogame_asset, required: false),
    (key: 'storage', title: 'Primary NVMe Storage', icon: Icons.save, required: true),
    (key: 'psu', title: 'Power Supply (PSU)', icon: Icons.bolt, required: true),
    (key: 'case', title: 'Chassis / Case', icon: Icons.desktop_windows, required: true),
    (key: 'cooler', title: 'CPU Cooling', icon: Icons.air, required: false),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BuilderCubit, BuilderState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.stateError,
            ),
          );
        }

        if (state.cartSyncSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.done_all, color: AppColors.stateSuccess),
                  const SizedBox(width: 8),
                  Text(state.cartSyncSuccessMessage!),
                ],
              ),
              backgroundColor: AppColors.surfaceElevated,
            ),
          );
        }

        if (state.lastSavedShareCode != null) {
          _showShareDialog(context, state.lastSavedShareCode!);
        }
      },
      builder: (context, state) {
        final cubit = context.read<BuilderCubit>();

        return Scaffold(
          backgroundColor: AppColors.surfaceBase,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceBase,
            elevation: 0,
            title: const Text(
              'PC Builder',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Hardware Encyclopedia',
                icon: const Icon(Icons.menu_book_outlined, color: AppColors.primaryCyan),
                onPressed: () => context.push('/hardware-explorer'),
              ),
              if (state.populatedCount > 0)
                IconButton(
                  tooltip: 'Clear Rig',
                  icon: const Icon(Icons.restart_alt, color: AppColors.textSecondary),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogCtx) => AlertDialog(
                        backgroundColor: AppColors.surfaceCard,
                        title: const Text('Reset Rig Config?'),
                        content: const Text('This will remove all selected components.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              cubit.clearRig();
                              Navigator.pop(dialogCtx);
                            },
                            child: const Text('Reset', style: TextStyle(color: AppColors.stateError)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    // Smart Builder v2 Entry Card
                    GestureDetector(
                      onTap: () => context.push('/smart-builder'),
                      child: Container(
                        padding: const EdgeInsetsDirectional.all(14),
                        margin: const EdgeInsetsDirectional.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCyan.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryCyan.withAlpha(110),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: AppColors.primaryCyan,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SMART BUILDER & SUITABILITY REPORT',
                                    style: TextStyle(
                                      color: AppColors.primaryCyan,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Check bottlenecks, workload scores & upgrade advisor',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.primaryCyan,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // 1. Live Telemetry & Wattage Meter Card
                    WattageMeterCard(
                      compatibility: state.compatibility,
                      populatedCount: state.populatedCount,
                      totalPriceInEgp: state.totalPriceInEgp,
                    ),
                    const SizedBox(height: 20),

                    // 2. Hardware Architecture Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'HARDWARE ARCHITECTURE',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                        if (state.isValidating)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryCyan),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 3. 8 Hardware Slots Checklist
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _slotDefinitions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final slot = _slotDefinitions[index];
                        final selectedProduct = state.selectedComponents[slot.key];

                        return ComponentSlotCard(
                          slotIndex: index + 1,
                          slotKey: slot.key,
                          slotTitle: slot.title,
                          slotIcon: slot.icon,
                          isRequired: slot.required,
                          component: selectedProduct,
                          onTapSelect: () async {
                            final chosen = await ComponentPickerDialog.show(
                              context,
                              slotKey: slot.key,
                              slotTitle: slot.title,
                              slotIcon: slot.icon,
                            );
                            if (chosen != null) {
                              cubit.selectComponent(slot.key, chosen);
                            }
                          },
                          onRemove: selectedProduct != null
                              ? () => cubit.removeComponent(slot.key)
                              : null,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 4. System Clearance & Logic Diagnostic Card
                    if (state.compatibility != null && state.compatibility!.checks.isNotEmpty) ...[
                      CompatibilityChecksSheet(checks: state.compatibility!.checks),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),

              // 5. Sticky Bottom Assembly Action Bar
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceBase,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.6),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sub-actions: Share & Save
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: state.populatedCount > 0 && !state.isSaving
                                  ? () => cubit.saveRig('Custom Cave X Rig')
                                  : null,
                              icon: const Icon(Icons.share, size: 16),
                              label: const Text('Share Build'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: BorderSide(color: AppColors.borderSubtle.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: state.populatedCount > 0 && !state.isSaving
                                  ? () => cubit.saveRig('My Dream Rig')
                                  : null,
                              icon: state.isSaving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryCyan),
                                    )
                                  : const Icon(Icons.bookmark_border, size: 16),
                              label: const Text('Save Rig'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: BorderSide(color: AppColors.borderSubtle.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Main Primary CTA: Add All X Items to Cart
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: state.populatedCount > 0 && !state.isAddingToCart
                              ? () => cubit.addRigToCart()
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryCyan,
                            foregroundColor: AppColors.surfaceBase,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                            shadowColor: AppColors.primaryCyan.withValues(alpha: 0.4),
                          ),
                          child: state.isAddingToCart
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.surfaceBase),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.shopping_cart_checkout, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Add All ${state.populatedCount} Items to Cart',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${state.totalPriceInEgp.toStringAsFixed(0)} EGP',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showShareDialog(BuildContext context, String shareCode) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Row(
          children: [
            Icon(Icons.verified, color: AppColors.primaryCyan),
            SizedBox(width: 8),
            Text('Rig Configuration Saved!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your custom hardware rig is saved and shareable with your friends or technician:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceBase,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    shareCode,
                    style: const TextStyle(
                      color: AppColors.primaryCyan,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 1.5,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18, color: AppColors.textPrimary),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: shareCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Share code copied to clipboard!')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Done', style: TextStyle(color: AppColors.primaryCyan)),
          ),
        ],
      ),
    );
  }
}
