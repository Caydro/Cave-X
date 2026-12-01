import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import 'package:cave_x/core/widgets/cyber_snackbar.dart';
import '../cubit/smart_builder_cubit.dart';
import '../cubit/smart_builder_state.dart';
import '../widgets/compatibility_banner_card.dart';
import '../widgets/compatible_part_picker_sheet.dart';
import '../widgets/saved_builds_sheet.dart';
import '../widgets/smart_builder_ui_helper.dart';
import '../widgets/smart_slot_card.dart';
import '../widgets/wattage_headroom_bar.dart';

class SmartBuilderPage extends StatelessWidget {
  const SmartBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SmartBuilderCubit>(),
      child: const _SmartBuilderView(),
    );
  }
}

class _SmartBuilderView extends StatelessWidget {
  const _SmartBuilderView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SmartBuilderCubit, SmartBuilderState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          CyberSnackBar.showError(
            context: context,
            message: state.errorMessage!,
          );
          context.read<SmartBuilderCubit>().clearMessages();
        } else if (state.successMessage != null) {
          CyberSnackBar.showSuccess(
            context: context,
            title: state.successMessage!,
            actionLabel: 'OK',
            onAction: () {},
          );
          context.read<SmartBuilderCubit>().clearMessages();
        }
      },
      builder: (context, state) {
        final cubit = context.read<SmartBuilderCubit>();

        return Scaffold(
          backgroundColor: AppColors.surfaceBase,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceBase,
            elevation: 0,
            title: const Text(
              'Smart PC Builder',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Laptop Finder',
                icon: const Icon(Icons.laptop_mac,
                    color: AppColors.primaryCyan),
                onPressed: () => context.push('/laptop-finder'),
              ),
              IconButton(
                tooltip: 'Can I Run It?',
                icon: const Icon(Icons.videogame_asset_outlined,
                    color: AppColors.primaryCyan),
                onPressed: () {
                  context.push(
                    '/can-i-run',
                    extra: {
                      'componentIds': state.selectedComponentIds,
                    },
                  );
                },
              ),
              IconButton(
                tooltip: 'Compare Builds',
                icon: const Icon(Icons.compare_arrows,
                    color: AppColors.primaryCyan),
                onPressed: () {
                  context.push(
                    '/smart-builder/compare',
                    extra: {
                      'buildAIds': state.selectedComponentIds,
                    },
                  );
                },
              ),
              IconButton(
                tooltip: 'Load Saved Build',
                icon: const Icon(Icons.folder_open_outlined,
                    color: AppColors.textSecondary),
                onPressed: () {
                  cubit.loadSavedBuilds();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: SavedBuildsSheet(
                        onSelectBuild: cubit.applySavedBuild,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Save Build',
                icon: state.isSavingBuild
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryCyan,
                        ),
                      )
                    : const Icon(Icons.bookmark_border,
                        color: AppColors.textSecondary),
                onPressed: state.isSavingBuild
                    ? null
                    : () => _showSaveDialog(context, cubit, state),
              ),
              if (state.populatedCount > 0)
                IconButton(
                  tooltip: 'Clear All',
                  icon: const Icon(Icons.restart_alt,
                      color: AppColors.textSecondary),
                  onPressed: cubit.clearAll,
                ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _ModeSwitch(
                      mode: state.mode,
                      onChanged: cubit.setMode,
                    ),
                    const SizedBox(height: 14),
                    CompatibilityBannerCard(
                      compatibility: state.compatibility,
                      isChecking: state.isCheckingCompatibility,
                    ),
                    const SizedBox(height: 12),
                    WattageHeadroomBar(
                      estimatedWattage: state.estimatedWattage,
                      recommendedPsuWattage: state.recommendedPsuWattage,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'TARGET WORKLOAD',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: SmartBuilderUiHelper.workloads.map((w) {
                          final selected =
                              state.selectedWorkloadCode == w.code;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              avatar: Icon(
                                w.icon,
                                size: 16,
                                color: selected
                                    ? AppColors.onPrimary
                                    : AppColors.primaryCyan,
                              ),
                              label: Text(w.label),
                              selected: selected,
                              onSelected: (_) => cubit.selectWorkload(w.code),
                              backgroundColor: AppColors.surfaceCard,
                              selectedColor: AppColors.primaryCyan,
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppColors.onPrimary
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primaryCyan
                                    : AppColors.borderSubtle,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'COMPONENTS (${state.populatedCount}/8)',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                        if (state.totalMsrpUsdCents > 0)
                          Text(
                            'Est. MSRP ${SmartBuilderUiHelper.formatUsdCents(state.totalMsrpUsdCents)}',
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...SmartBuilderUiHelper.slots.map((slot) {
                      final part = state.selectedParts[slot.key];
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 10),
                        child: SmartSlotCard(
                          slot: slot,
                          selectedPart: part,
                          onTapSelect: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => CompatiblePartPickerSheet(
                                slotCode: slot.key,
                                slotTitle: slot.title,
                                compatibleWithIds:
                                    cubit.compatibleWithIdsForSlot(slot.key),
                                onSelected: (component) =>
                                    cubit.selectPart(slot.key, component),
                              ),
                            );
                          },
                          onRemove: part != null
                              ? () => cubit.removePart(slot.key)
                              : null,
                        ),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                border: Border(
                  top: BorderSide(color: AppColors.borderSubtle),
                ),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      context.push(
                        '/smart-builder/compare',
                        extra: {
                          'buildAIds': state.selectedComponentIds,
                        },
                      );
                    },
                    icon: const Icon(Icons.compare_arrows, size: 18),
                    label: const Text('Compare'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderSubtle),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: state.canGenerateReport
                          ? () {
                              context.push(
                                '/smart-builder/report',
                                extra: {
                                  'componentIds': state.selectedComponentIds,
                                  'workloadCode': state.selectedWorkloadCode,
                                },
                              );
                            }
                          : null,
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text('Generate Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        foregroundColor: AppColors.onPrimary,
                        disabledBackgroundColor: AppColors.surfaceElevated,
                        disabledForegroundColor: AppColors.textMuted,
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: 14,
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSaveDialog(
    BuildContext context,
    SmartBuilderCubit cubit,
    SmartBuilderState state,
  ) async {
    final controller = TextEditingController(
      text: state.activeSavedBuild?.name ?? '',
    );
    bool isPublic = state.activeSavedBuild?.isPublic ?? false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: AppColors.surfaceCard,
              title: const Text(
                'Save Build',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Build Name',
                      hintText: 'e.g., 1440p Gaming Rig',
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: const Text(
                      'Public Share Link',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                    value: isPublic,
                    activeColor: AppColors.primaryCyan,
                    onChanged: (v) => setState(() => isPublic = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(88, 42),
                  ),
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) return;
                    Navigator.of(dialogContext).pop();
                    cubit.saveBuild(name: name, isPublic: isPublic);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }
}

class _ModeSwitch extends StatelessWidget {
  final SmartBuilderMode mode;
  final ValueChanged<SmartBuilderMode> onChanged;

  const _ModeSwitch({
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeOption(
              label: 'Custom Desktop',
              icon: Icons.build_outlined,
              selected: mode == SmartBuilderMode.customDesktop,
              onTap: () => onChanged(SmartBuilderMode.customDesktop),
            ),
          ),
          Expanded(
            child: _ModeOption(
              label: 'My Current PC',
              icon: Icons.computer,
              selected: mode == SmartBuilderMode.myCurrentPc,
              onTap: () => onChanged(SmartBuilderMode.myCurrentPc),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryCyan : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.onPrimary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
