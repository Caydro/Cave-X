import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/build_comparison_entity.dart';
import '../cubit/compare_builds_cubit.dart';
import '../cubit/compare_builds_state.dart';
import '../widgets/smart_builder_ui_helper.dart';

class CompareBuildsPage extends StatelessWidget {
  final List<int>? buildAIds;
  final List<int>? buildBIds;
  final String? workloadCode;

  const CompareBuildsPage({
    super.key,
    this.buildAIds,
    this.buildBIds,
    this.workloadCode,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (_) {
        final cubit = sl<CompareBuildsCubit>();
        if ((buildAIds?.isNotEmpty ?? false) &&
            (buildBIds?.isNotEmpty ?? false)) {
          cubit.compare(
            buildAIds: buildAIds!,
            buildBIds: buildBIds!,
            workloadCode: workloadCode,
            locale: locale,
          );
        }
        return cubit;
      },
      child: _CompareBuildsView(
        initialBuildAIds: buildAIds ?? const [],
        initialBuildBIds: buildBIds ?? const [],
        workloadCode: workloadCode,
      ),
    );
  }
}

class _CompareBuildsView extends StatelessWidget {
  final List<int> initialBuildAIds;
  final List<int> initialBuildBIds;
  final String? workloadCode;

  const _CompareBuildsView({
    required this.initialBuildAIds,
    required this.initialBuildBIds,
    this.workloadCode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        elevation: 0,
        title: const Text(
          'Compare Builds',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: BlocBuilder<CompareBuildsCubit, CompareBuildsState>(
        builder: (context, state) {
          if (state is CompareBuildsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is CompareBuildsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          if (state is CompareBuildsLoaded) {
            return _ComparisonBody(comparison: state.comparison);
          }

          return Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.compare_arrows,
                    color: AppColors.primaryCyan,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    initialBuildAIds.isEmpty
                        ? 'Select components in Smart Builder first, then pick a second build to compare side-by-side.'
                        : 'Build A (${initialBuildAIds.length} parts) ready. Provide Build B component IDs to compare.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ComparisonBody extends StatelessWidget {
  final BuildComparisonEntity comparison;

  const _ComparisonBody({required this.comparison});

  @override
  Widget build(BuildContext context) {
    final deltas = comparison.deltas;
    final winnerLabel = switch (deltas.winner) {
      'build_a' => 'Build A Wins',
      'build_b' => 'Build B Wins',
      _ => 'Tie',
    };

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 32),
      children: [
        Container(
          padding: const EdgeInsetsDirectional.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryCyan.withAlpha(24),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primaryCyan.withAlpha(110)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                winnerLabel,
                style: const TextStyle(
                  color: AppColors.primaryCyan,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              Text(
                'Score Delta: ${deltas.overallScoreDelta >= 0 ? '+' : ''}${deltas.overallScoreDelta.toStringAsFixed(1)}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _BuildColumnHeader(
                title: 'Build A',
                score: comparison.buildA.summary.overallScore,
                wattage: comparison.buildA.power.estimatedWattage,
                msrpCents: comparison.buildA.summary.totalMsrpUsdCents,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BuildColumnHeader(
                title: 'Build B',
                score: comparison.buildB.summary.overallScore,
                wattage: comparison.buildB.power.estimatedWattage,
                msrpCents: comparison.buildB.summary.totalMsrpUsdCents,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'WORKLOAD DELTAS',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 10),
        ...deltas.workloads.map((w) {
          final deltaColor = w.delta > 0
              ? AppColors.stateSuccess
              : (w.delta < 0 ? AppColors.stateError : AppColors.textSecondary);
          return Semantics(
            label: '${w.name} comparison',
            value:
                'Build A ${w.scoreA.toStringAsFixed(0)}, Build B ${w.scoreB.toStringAsFixed(0)}',
            child: Container(
              margin: const EdgeInsetsDirectional.only(bottom: 10),
              padding: const EdgeInsetsDirectional.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      w.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      w.scoreA.toStringAsFixed(0),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      w.scoreB.toStringAsFixed(0),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${w.delta >= 0 ? '+' : ''}${w.delta.toStringAsFixed(1)}',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: deltaColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _BuildColumnHeader extends StatelessWidget {
  final String title;
  final double score;
  final int wattage;
  final int msrpCents;

  const _BuildColumnHeader({
    required this.title,
    required this.score,
    required this.wattage,
    required this.msrpCents,
  });

  @override
  Widget build(BuildContext context) {
    final color = SmartBuilderUiHelper.scoreColor(score);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${score.toStringAsFixed(0)} / 100',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${wattage}W • ${SmartBuilderUiHelper.formatUsdCents(msrpCents)}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
