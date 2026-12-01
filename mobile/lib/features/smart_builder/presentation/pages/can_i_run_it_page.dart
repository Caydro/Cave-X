import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/software_compatibility_entity.dart';
import '../cubit/can_i_run_it_cubit.dart';
import '../cubit/can_i_run_it_state.dart';

class CanIRunItPage extends StatelessWidget {
  final List<int> componentIds;
  final int? laptopConfigurationId;
  final String? targetLabel;

  const CanIRunItPage({
    super.key,
    this.componentIds = const [],
    this.laptopConfigurationId,
    this.targetLabel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CanIRunItCubit>()
        ..init(
          componentIds: componentIds,
          laptopConfigurationId: laptopConfigurationId,
          targetLabel: targetLabel,
        ),
      child: const _CanIRunItView(),
    );
  }
}

class _CanIRunItView extends StatefulWidget {
  const _CanIRunItView();

  @override
  State<_CanIRunItView> createState() => _CanIRunItViewState();
}

class _CanIRunItViewState extends State<_CanIRunItView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        elevation: 0,
        title: const Text(
          'Can I Run It?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
      ),
      body: BlocBuilder<CanIRunItCubit, CanIRunItState>(
        builder: (context, state) {
          final cubit = context.read<CanIRunItCubit>();

          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
            children: [
              _TargetHardwareBanner(state: state),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: cubit.onSearchChanged,
                onSubmitted: cubit.searchNow,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search games or apps (Cyberpunk 2077, Blender...)...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.surfaceCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: CanIRunItCubit.kinds.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final kind = CanIRunItCubit.kinds[index];
                    final selected = state.activeKind == kind.code;
                    return ChoiceChip(
                      label: Text(kind.label),
                      selected: selected,
                      onSelected: (_) => cubit.selectKind(kind.code),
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
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (state.isChecking) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(vertical: 20),
                    child:
                        CircularProgressIndicator(color: AppColors.primaryCyan),
                  ),
                ),
              ] else if (state.checkError != null) ...[
                Container(
                  padding: const EdgeInsetsDirectional.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.stateError.withAlpha(24),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.stateError.withAlpha(100)),
                  ),
                  child: Text(
                    state.checkError!,
                    style: const TextStyle(color: AppColors.stateError),
                  ),
                ),
                const SizedBox(height: 16),
              ] else if (state.checkResult != null &&
                  state.checkResult!.results.isNotEmpty) ...[
                ...state.checkResult!.results.map(
                  (entry) => Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 14),
                    child: _CheckResultCard(entry: entry),
                  ),
                ),
              ],
              const Text(
                'SELECT SOFTWARE OR GAME',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 8),
              if (state.isLoadingSoftware)
                const Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(vertical: 24),
                    child:
                        CircularProgressIndicator(color: AppColors.primaryCyan),
                  ),
                )
              else if (state.softwareError != null)
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
                  child: Text(
                    state.softwareError!,
                    style: const TextStyle(color: AppColors.stateError),
                  ),
                )
              else if (state.softwareList.isEmpty)
                const Padding(
                  padding: EdgeInsetsDirectional.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No matching software titles found.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else ...[
                ...state.softwareList.map(
                  (sw) => Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: _SoftwareTile(
                      software: sw,
                      isSelected: state.selectedSoftware?.id == sw.id,
                      onTap: () => cubit.checkCompatibility(sw),
                    ),
                  ),
                ),
                if (state.hasMore)
                  Center(
                    child: TextButton(
                      onPressed:
                          state.isLoadingMore ? null : cubit.loadMoreSoftware,
                      child: state.isLoadingMore
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryCyan,
                              ),
                            )
                          : const Text('Load More Software'),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TargetHardwareBanner extends StatelessWidget {
  final CanIRunItState state;

  const _TargetHardwareBanner({required this.state});

  @override
  Widget build(BuildContext context) {
    final hasTarget = state.hasHardwareTarget;
    final label = state.targetLabel ??
        (state.laptopConfigurationId != null
            ? 'Laptop Config #${state.laptopConfigurationId}'
            : state.componentIds.isNotEmpty
                ? 'Current PC Build (${state.componentIds.length} parts)'
                : 'No PC build or laptop selected');

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasTarget
              ? AppColors.primaryCyan.withAlpha(90)
              : AppColors.stateWarning.withAlpha(90),
        ),
      ),
      child: Row(
        children: [
          Icon(
            state.laptopConfigurationId != null
                ? Icons.laptop_mac
                : Icons.memory,
            color:
                hasTarget ? AppColors.primaryCyan : AppColors.stateWarning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TARGET HARDWARE',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (!hasTarget)
            TextButton(
              onPressed: () => context.push('/smart-builder'),
              child: const Text('Pick Build'),
            ),
        ],
      ),
    );
  }
}

class _SoftwareTile extends StatelessWidget {
  final SoftwareTitleEntity software;
  final bool isSelected;
  final VoidCallback onTap;

  const _SoftwareTile({
    required this.software,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryCyan.withAlpha(18)
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryCyan : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    software.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      software.kind.toUpperCase(),
                      if (software.vendor != null) software.vendor!,
                      if (software.releaseYear != null)
                        '${software.releaseYear}',
                    ].join(' • '),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Text(
              'Check',
              style: TextStyle(
                color: AppColors.primaryCyan,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.play_arrow_rounded,
                color: AppColors.primaryCyan, size: 18),
          ],
        ),
      ),
    );
  }
}

class _CheckResultCard extends StatelessWidget {
  final SoftwareCheckEntryEntity entry;

  const _CheckResultCard({required this.entry});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pass':
        return AppColors.stateSuccess;
      case 'marginal':
        return AppColors.stateWarning;
      default:
        return AppColors.stateError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final overallColor = _statusColor(entry.overallStatus);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: overallColor.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.software.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StatusBadge(
                label: entry.overallStatus.toUpperCase(),
                color: overallColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...entry.tierResults.map(
            (tier) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: _TierResultBlock(
                tier: tier,
                statusColor: _statusColor(tier.status),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TierResultBlock extends StatelessWidget {
  final SoftwareTierResultEntity tier;
  final Color statusColor;

  const _TierResultBlock({
    required this.tier,
    required this.statusColor,
  });

  String _tierTitle(String raw) {
    if (raw.isEmpty) return raw;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: statusColor.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _tierTitle(tier.tier),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (tier.targetResolution != null || tier.targetFps != null) ...[
                const SizedBox(width: 8),
                Text(
                  [
                    if (tier.targetResolution != null) tier.targetResolution!,
                    if (tier.targetFps != null) '${tier.targetFps} FPS',
                  ].join(' @ '),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
              const Spacer(),
              _StatusBadge(
                label: tier.status.toUpperCase(),
                color: statusColor,
              ),
            ],
          ),
          if (tier.summary != null && tier.summary!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              tier.summary!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
          if (tier.deltas.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...tier.deltas.map(
              (delta) => Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      delta.status == 'pass'
                          ? Icons.check_circle_outline
                          : (delta.status == 'marginal'
                              ? Icons.warning_amber_rounded
                              : Icons.cancel_outlined),
                      size: 14,
                      color: delta.status == 'pass'
                          ? AppColors.stateSuccess
                          : (delta.status == 'marginal'
                              ? AppColors.stateWarning
                              : AppColors.stateError),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        delta.message.isNotEmpty
                            ? delta.message
                            : '${delta.metric.toUpperCase()}: ${delta.actualValue ?? '-'} vs ${delta.requiredValue ?? '-'}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
