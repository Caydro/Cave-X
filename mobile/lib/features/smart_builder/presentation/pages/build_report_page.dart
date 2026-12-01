import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cave_x/core/config/app_config.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import 'package:cave_x/core/widgets/cyber_snackbar.dart';
import 'package:cave_x/features/cart/presentation/cubit/cart_cubit.dart';
import '../../domain/entities/build_report_entity.dart';
import '../cubit/report_cubit.dart';
import '../cubit/report_state.dart';
import '../widgets/smart_builder_ui_helper.dart';
import '../widgets/wattage_headroom_bar.dart';

class BuildReportPage extends StatelessWidget {
  final List<int>? componentIds;
  final int? laptopConfigurationId;
  final String? workloadCode;
  final String? shareToken;

  const BuildReportPage({
    super.key,
    this.componentIds,
    this.laptopConfigurationId,
    this.workloadCode,
    this.shareToken,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (_) {
        final cubit = sl<ReportCubit>();
        if (shareToken != null && shareToken!.isNotEmpty) {
          cubit.loadSharedReport(shareToken: shareToken!, locale: locale);
        } else {
          cubit.generateReport(
            componentIds: componentIds ?? const [],
            laptopConfigurationId: laptopConfigurationId,
            workloadCode: workloadCode,
            locale: locale,
          );
        }
        return cubit;
      },
      child: const _BuildReportView(),
    );
  }
}

class _BuildReportView extends StatelessWidget {
  const _BuildReportView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        elevation: 0,
        title: const Text(
          'Suitability Report',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          BlocBuilder<ReportCubit, ReportState>(
            builder: (context, state) {
              if (state is! ReportLoaded) return const SizedBox.shrink();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Export / Print Report',
                    icon: const Icon(Icons.print_outlined,
                        color: AppColors.primaryCyan),
                    onPressed: () => _exportReport(context, state.report),
                  ),
                  IconButton(
                    tooltip: 'Share Report Link',
                    icon: const Icon(Icons.share_outlined,
                        color: AppColors.primaryCyan),
                    onPressed: () {
                      final token = state.report.shareToken ??
                          state.report.meta.buildHash;
                      Clipboard.setData(ClipboardData(text: token));
                      CyberSnackBar.showSuccess(
                        context: context,
                        title: 'Report link copied to clipboard',
                        actionLabel: 'OK',
                        onAction: () {},
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ReportCubit, ReportState>(
        builder: (context, state) {
          if (state is ReportLoading || state is ReportInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is ReportError) {
            return Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.stateError,
                      size: 44,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ReportLoaded) {
            return _ReportBody(state: state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  final ReportLoaded state;

  const _ReportBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final report = state.report;
    final selectedWorkload = state.selectedWorkload;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 32),
      children: [
        _ScoreHeroCard(summary: report.summary, buildName: report.buildName),
        const SizedBox(height: 14),
        WattageHeadroomBar(
          estimatedWattage: report.power.estimatedWattage,
          recommendedPsuWattage: report.power.recommendedPsuWattage,
          psuWattage: report.power.psuWattage,
          headroomPct: report.power.headroomPct,
          status: report.power.status,
        ),
        if (report.workloads.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'WORKLOAD SUITABILITY',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: report.workloads.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final w = report.workloads[index];
                final isSelected =
                    selectedWorkload?.workloadCode == w.workloadCode;
                final color = SmartBuilderUiHelper.scoreColor(w.score);

                return Semantics(
                  label: '${w.name} suitability score',
                  value: '${w.score.toStringAsFixed(0)} out of 100, ${w.verdict}',
                  child: GestureDetector(
                    onTap: () => context
                        .read<ReportCubit>()
                        .selectWorkload(w.workloadCode),
                    child: Container(
                      width: 148,
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryCyan
                              : AppColors.borderSubtle,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            w.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                w.score.toStringAsFixed(0),
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(28),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  w.verdict,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (selectedWorkload != null) ...[
            const SizedBox(height: 12),
            _WorkloadDetailsCard(workload: selectedWorkload),
          ],
        ],
        if (report.bottlenecks.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'BOTTLENECK ALERTS',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          ...report.bottlenecks.map(
            (b) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: _BottleneckCard(bottleneck: b),
            ),
          ),
        ],
        if (report.upgrades.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'UPGRADE ADVISOR',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          ...report.upgrades.map(
            (u) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: _UpgradeCard(upgrade: u),
            ),
          ),
        ],
        if (report.disclaimers.isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DISCLAIMERS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                ...report.disclaimers.map(
                  (d) => Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 4),
                    child: Text(
                      '• $d',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _exportReport(context, report),
            icon: const Icon(Icons.print_outlined),
            label: const Text('Export / Print Report'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryCyan,
              side: const BorderSide(color: AppColors.primaryCyan),
              padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _exportReport(
    BuildContext context, BuildReportEntity report) async {
  final token = report.shareToken;
  if (token == null || token.isEmpty) {
    final fallback = report.meta.buildHash;
    await Clipboard.setData(ClipboardData(text: fallback));
    if (!context.mounted) return;
    CyberSnackBar.showSuccess(
      context: context,
      title: 'Share token unavailable — build hash copied to clipboard',
      actionLabel: 'OK',
      onAction: () {},
    );
    return;
  }

  final base = AppConfig.instance.apiBaseUrl.endsWith('/')
      ? AppConfig.instance.apiBaseUrl.substring(
          0, AppConfig.instance.apiBaseUrl.length - 1)
      : AppConfig.instance.apiBaseUrl;
  final locale = Localizations.localeOf(context).languageCode;
  final exportUrl = '$base/builder/reports/$token/export?locale=$locale';
  final uri = Uri.tryParse(exportUrl);

  var launched = false;
  if (uri != null) {
    try {
      if (await canLaunchUrl(uri)) {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      launched = false;
    }
  }

  if (!launched) {
    await Clipboard.setData(ClipboardData(text: exportUrl));
    if (!context.mounted) return;
    CyberSnackBar.showSuccess(
      context: context,
      title: 'Export URL copied to clipboard',
      actionLabel: 'OK',
      onAction: () {},
    );
  }
}

class _ScoreHeroCard extends StatelessWidget {
  final ReportSummaryEntity summary;
  final String? buildName;

  const _ScoreHeroCard({
    required this.summary,
    this.buildName,
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = SmartBuilderUiHelper.scoreColor(summary.overallScore);
    return Semantics(
      label: 'Overall Build Suitability Score',
      value: '${summary.overallScore.toStringAsFixed(0)} out of 100, ${summary.verdict}',
      child: Container(
        padding: const EdgeInsetsDirectional.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scoreColor.withAlpha(100)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 82,
              height: 82,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  CircularProgressIndicator(
                    value: (summary.overallScore / 100).clamp(0.0, 1.0),
                    strokeWidth: 8,
                    backgroundColor: AppColors.surfaceElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  ),
                  Text(
                    summary.overallScore.toStringAsFixed(0),
                    style: TextStyle(
                      color: scoreColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (buildName != null && buildName!.isNotEmpty)
                    Text(
                      buildName!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    summary.verdict,
                    style: TextStyle(
                      color: scoreColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Pill(
                        label: summary.isCompatible
                            ? 'Compatible'
                            : 'Compatibility Issue',
                        color: summary.isCompatible
                            ? AppColors.stateSuccess
                            : AppColors.stateError,
                      ),
                      _Pill(
                        label:
                            '${summary.bottleneckCount} Bottleneck(s)',
                        color: summary.bottleneckCount > 0
                            ? AppColors.stateWarning
                            : AppColors.primaryCyan,
                      ),
                      if (summary.totalMsrpUsdCents > 0)
                        _Pill(
                          label: SmartBuilderUiHelper.formatUsdCents(
                            summary.totalMsrpUsdCents,
                          ),
                          color: AppColors.textSecondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _WorkloadDetailsCard extends StatelessWidget {
  final ReportWorkloadEntity workload;

  const _WorkloadDetailsCard({required this.workload});

  @override
  Widget build(BuildContext context) {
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
            '${workload.name} Breakdown',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          if (workload.blockers.isNotEmpty) ...[
            const Text(
              'Blockers',
              style: TextStyle(
                color: AppColors.stateError,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            ...workload.blockers.map(
              (b) => Text(
                '• $b',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (workload.strengths.isNotEmpty) ...[
            const Text(
              'Strengths',
              style: TextStyle(
                color: AppColors.stateSuccess,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            ...workload.strengths.map(
              (s) => Text(
                '• $s',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (workload.weaknesses.isNotEmpty) ...[
            const Text(
              'Weaknesses',
              style: TextStyle(
                color: AppColors.stateWarning,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            ...workload.weaknesses.map(
              (w) => Text(
                '• $w',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottleneckCard extends StatelessWidget {
  final ReportBottleneckEntity bottleneck;

  const _BottleneckCard({required this.bottleneck});

  @override
  Widget build(BuildContext context) {
    final color = SmartBuilderUiHelper.statusColor(bottleneck.severity);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bottleneck.message,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (bottleneck.suggestedFix.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Fix: ${bottleneck.suggestedFix}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  final ReportUpgradeEntity upgrade;

  const _UpgradeCard({required this.upgrade});

  @override
  Widget build(BuildContext context) {
    final storeProductId = upgrade.primaryStoreProductId;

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
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryCyan.withAlpha(28),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  upgrade.slot.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryCyan,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  upgrade.recommendedComponentName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '+${upgrade.scoreGain.toStringAsFixed(1)} pts',
                style: const TextStyle(
                  color: AppColors.stateSuccess,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            upgrade.reason,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          if (storeProductId != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<CartCubit>().addToCart(productId: storeProductId);
                  CyberSnackBar.showSuccess(
                    context: context,
                    title: 'Added ${upgrade.recommendedComponentName} to cart',
                  );
                },
                icon: const Icon(Icons.add_shopping_cart, size: 16),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
