import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';

import '../../domain/entities/hardware_component_entity.dart';
import '../cubit/hardware_detail_cubit.dart';
import '../cubit/hardware_detail_state.dart';
import '../widgets/hardware_ui_helper.dart';

class HardwareDetailPage extends StatefulWidget {
  final String typeCode;
  final String slug;

  const HardwareDetailPage({
    super.key,
    required this.typeCode,
    required this.slug,
  });

  @override
  State<HardwareDetailPage> createState() => _HardwareDetailPageState();
}

class _HardwareDetailPageState extends State<HardwareDetailPage> {
  late final HardwareDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<HardwareDetailCubit>()
      ..loadDetail(typeCode: widget.typeCode, slug: widget.slug);
  }

  @override
  void didUpdateWidget(covariant HardwareDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.typeCode != widget.typeCode || oldWidget.slug != widget.slug) {
      _cubit.loadDetail(typeCode: widget.typeCode, slug: widget.slug);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceBase,
          elevation: 0,
          title: Text(
            widget.typeCode.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primaryCyan,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        body: BlocBuilder<HardwareDetailCubit, HardwareDetailState>(
          builder: (context, state) {
            if (state is HardwareDetailInitial ||
                state is HardwareDetailLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryCyan),
              );
            }

            if (state is HardwareDetailError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 52,
                        color: AppColors.stateError,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _cubit.loadDetail(
                          typeCode: widget.typeCode,
                          slug: widget.slug,
                        ),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is HardwareDetailEmpty) {
              return const Center(
                child: Text(
                  'Component not found.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }

            if (state is HardwareDetailLoaded) {
              return _buildContent(
                context,
                state.component,
                state.similarComponents,
                state.isLoadingSimilar,
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HardwareComponentEntity component,
    List<HardwareComponentEntity> similar,
    bool isLoadingSimilar,
  ) {
    final specEntries = component.specs.entries
        .where((e) => e.value != null && e.value.toString().isNotEmpty)
        .toList();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hero Header Card
                _buildHeroCard(component),
                const SizedBox(height: 20),

                // 2. Scores with Confidence Badges
                if (component.scores.isNotEmpty) ...[
                  const Text(
                    'PERFORMANCE BENCHMARKS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildScoresSection(component.scores),
                  const SizedBox(height: 20),
                ],

                // 3. Key Spec Grid
                if (specEntries.isNotEmpty) ...[
                  const Text(
                    'TECHNICAL SPECIFICATIONS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSpecsGrid(specEntries),
                  const SizedBox(height: 20),
                ],

                // 4. Predecessor & Successor Lineage
                if (component.predecessor != null ||
                    component.successor != null) ...[
                  const Text(
                    'GENERATION LINEAGE',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildLineageRow(context, component),
                  const SizedBox(height: 20),
                ],

                // 5. Similar Parts Row
                if (isLoadingSimilar || similar.isNotEmpty) ...[
                  const Text(
                    'SIMILAR HARDWARE',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSimilarRow(context, similar, isLoadingSimilar),
                ],
              ],
            ),
          ),
        ),

        // Sticky Store CTA Bar
        _buildStoreCtaBar(context, component),
      ],
    );
  }

  Widget _buildHeroCard(HardwareComponentEntity component) {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.4)),
            ),
            child: component.imagePath != null &&
                    component.imagePath!.startsWith('http')
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.network(
                      component.imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        HardwareUiHelper.iconForType(component.typeCode),
                        color: AppColors.primaryCyan,
                        size: 36,
                      ),
                    ),
                  )
                : Icon(
                    HardwareUiHelper.iconForType(component.typeCode),
                    color: AppColors.primaryCyan,
                    size: 36,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (component.manufacturerName != null)
                      _badge(
                        component.manufacturerName!.toUpperCase(),
                        AppColors.primaryCyan,
                      ),
                    if (component.releaseYear != null)
                      _badge('${component.releaseYear}', AppColors.textSecondary),
                    if (component.segment != null)
                      _badge(component.segment!, AppColors.secondaryOrange),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  component.displayName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                if (component.architecture != null || component.codename != null)
                  Text(
                    [
                      if (component.architecture != null) component.architecture!,
                      if (component.codename != null) component.codename!,
                    ].join(' • '),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                if (component.msrpUsd != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Launch MSRP: \$${component.msrpUsd!.toStringAsFixed(0)}',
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
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildScoresSection(List<HardwareScoreEntity> scores) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: scores.map((score) {
          final confColor = HardwareUiHelper.confidenceColor(score.confidence);
          final barColor = HardwareUiHelper.scoreColor(score.normalizedScore);
          return Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        HardwareUiHelper.formatSpecKey(score.metricKey),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      margin: const EdgeInsetsDirectional.only(end: 8),
                      decoration: BoxDecoration(
                        color: confColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${score.confidence.toUpperCase()} CONF.',
                        style: TextStyle(
                          color: confColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${score.normalizedScore.toStringAsFixed(0)}/100',
                      style: TextStyle(
                        color: barColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (score.normalizedScore / 100).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: AppColors.surfaceElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSpecsGrid(List<MapEntry<String, dynamic>> entries) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.3,
      ),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                HardwareUiHelper.formatSpecKey(entry.key),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                HardwareUiHelper.formatSpecValue(entry.key, entry.value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLineageRow(
    BuildContext context,
    HardwareComponentEntity component,
  ) {
    return Row(
      children: [
        if (component.predecessor != null)
          Expanded(
            child: _lineageCard(
              context,
              label: 'PREDECESSOR',
              ref: component.predecessor!,
              icon: Icons.arrow_back,
            ),
          ),
        if (component.predecessor != null && component.successor != null)
          const SizedBox(width: 10),
        if (component.successor != null)
          Expanded(
            child: _lineageCard(
              context,
              label: 'SUCCESSOR',
              ref: component.successor!,
              icon: Icons.arrow_forward,
            ),
          ),
      ],
    );
  }

  Widget _lineageCard(
    BuildContext context, {
    required String label,
    required HardwareRelatedRefEntity ref,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () => context.push('/hardware/${ref.typeCode}/${ref.slug}'),
      child: Container(
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: AppColors.primaryCyan),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.primaryCyan,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ref.displayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimilarRow(
    BuildContext context,
    List<HardwareComponentEntity> similar,
    bool isLoading,
  ) {
    if (isLoading) {
      return const SizedBox(
        height: 110,
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryCyan,
            strokeWidth: 2,
          ),
        ),
      );
    }

    return SizedBox(
      height: 124,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: similar.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = similar[index];
          final score = item.listSummary.headlineScore?.score;
          return GestureDetector(
            onTap: () =>
                context.push('/hardware/${item.typeCode}/${item.slug}'),
            child: Container(
              width: 185,
              padding: const EdgeInsetsDirectional.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.manufacturerName ?? item.typeCode.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primaryCyan,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.releaseYear != null)
                        Text(
                          '${item.releaseYear}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      item.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (score != null)
                    Text(
                      'Score: ${score.toStringAsFixed(0)}/100',
                      style: TextStyle(
                        color: HardwareUiHelper.scoreColor(score),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStoreCtaBar(
    BuildContext context,
    HardwareComponentEntity component,
  ) {
    final link = component.storeLink;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.surfaceBase,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: link != null && link.productSlug.isNotEmpty
            ? SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/product/${link.productSlug}'),
                  icon: const Icon(Icons.storefront),
                  label: Text(
                    link.effectivePriceInEgp != null
                        ? 'Available at Cave X — EGP ${link.effectivePriceInEgp!.toStringAsFixed(0)}'
                        : 'Available at Cave X',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCyan,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            : SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.push('/catalog', extra: component.displayName),
                  icon: const Icon(Icons.search),
                  label: const Text(
                    'Find similar in store',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryCyan,
                    side: const BorderSide(color: AppColors.primaryCyan),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
