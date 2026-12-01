import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/laptop_entity.dart';
import '../cubit/laptop_finder_cubit.dart';
import '../cubit/laptop_finder_state.dart';
import '../widgets/smart_builder_ui_helper.dart';

class LaptopFinderPage extends StatelessWidget {
  final String? initialCategory;

  const LaptopFinderPage({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LaptopFinderCubit>()
        ..loadInitial(category: initialCategory),
      child: const _LaptopFinderView(),
    );
  }
}

class _LaptopFinderView extends StatefulWidget {
  const _LaptopFinderView();

  @override
  State<_LaptopFinderView> createState() => _LaptopFinderViewState();
}

class _LaptopFinderViewState extends State<_LaptopFinderView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<LaptopFinderCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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
          'Laptop Finder',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: context.read<LaptopFinderCubit>().onSearchChanged,
              onSubmitted: context.read<LaptopFinderCubit>().searchNow,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search laptops (e.g. ROG Zephyrus, MacBook, Legion)...',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          context.read<LaptopFinderCubit>().searchNow('');
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surfaceCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
              ),
            ),
          ),
          BlocBuilder<LaptopFinderCubit, LaptopFinderState>(
            builder: (context, state) {
              final activeCategory = state is LaptopFinderLoaded
                  ? state.activeCategory
                  : (state is LaptopFinderLoading
                      ? state.activeCategory
                      : context.read<LaptopFinderCubit>().activeCategory);

              return SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                  itemCount: LaptopFinderCubit.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = LaptopFinderCubit.categories[index];
                    final selected = activeCategory == cat.code;
                    return ChoiceChip(
                      label: Text(cat.label),
                      selected: selected,
                      onSelected: (_) => context
                          .read<LaptopFinderCubit>()
                          .selectCategory(cat.code),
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
              );
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BlocBuilder<LaptopFinderCubit, LaptopFinderState>(
              builder: (context, state) {
                if (state is LaptopFinderLoading ||
                    state is LaptopFinderInitial) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primaryCyan),
                  );
                }

                if (state is LaptopFinderError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              color: AppColors.stateError, size: 42),
                          const SizedBox(height: 12),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => context
                                .read<LaptopFinderCubit>()
                                .loadInitial(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is LaptopFinderLoaded) {
                  if (state.laptops.isEmpty) {
                    return const Center(
                      child: Text(
                        'No laptops match your filters.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primaryCyan,
                    onRefresh: () =>
                        context.read<LaptopFinderCubit>().loadInitial(),
                    child: ListView.separated(
                      controller: _scrollController,
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
                      itemCount: state.laptops.length +
                          (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= state.laptops.length) {
                          return const Padding(
                            padding: EdgeInsetsDirectional.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryCyan,
                              ),
                            ),
                          );
                        }
                        final laptop = state.laptops[index];
                        return _LaptopCard(
                          laptop: laptop,
                          onTap: () => _openConfigPicker(context, laptop),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openConfigPicker(BuildContext context, LaptopModelEntity laptop) {
    final cubit = context.read<LaptopFinderCubit>();
    cubit.loadLaptopDetail(laptop);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _LaptopConfigPickerSheet(initialLaptop: laptop),
      ),
    );
  }
}

class _LaptopCard extends StatelessWidget {
  final LaptopModelEntity laptop;
  final VoidCallback onTap;

  const _LaptopCard({
    required this.laptop,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final specs = <String>[
      if (laptop.screenSizeIn != null)
        '${laptop.screenSizeIn!.toStringAsFixed(1)}" ${laptop.resolution ?? ''}'
            .trim(),
      if (laptop.refreshHz != null) '${laptop.refreshHz}Hz',
      if (laptop.weightKg != null)
        '${laptop.weightKg!.toStringAsFixed(2)} kg',
      if (laptop.batteryWh != null)
        '${laptop.batteryWh!.toStringAsFixed(0)}Wh',
    ];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCyan.withAlpha(22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.laptop_mac,
                    color: AppColors.primaryCyan,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (laptop.manufacturerName != null ||
                          laptop.category != null)
                        Row(
                          children: [
                            if (laptop.manufacturerName != null)
                              Text(
                                laptop.manufacturerName!.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primaryCyan,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            if (laptop.category != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  laptop.category!.toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      const SizedBox(height: 3),
                      Text(
                        laptop.displayName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (laptop.headlineScore != null)
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: SmartBuilderUiHelper.scoreColor(
                              laptop.headlineScore!)
                          .withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      laptop.headlineScore!.toStringAsFixed(0),
                      style: TextStyle(
                        color: SmartBuilderUiHelper.scoreColor(
                            laptop.headlineScore!),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            if (specs.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: specs
                    .map(
                      (s) => Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          s,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  laptop.configurations.isNotEmpty
                      ? '${laptop.configurations.length} configuration(s)'
                      : 'Tap to view configurations',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Select Config',
                      style: TextStyle(
                        color: AppColors.primaryCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right,
                        size: 16, color: AppColors.primaryCyan),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LaptopConfigPickerSheet extends StatefulWidget {
  final LaptopModelEntity initialLaptop;

  const _LaptopConfigPickerSheet({required this.initialLaptop});

  @override
  State<_LaptopConfigPickerSheet> createState() =>
      _LaptopConfigPickerSheetState();
}

class _LaptopConfigPickerSheetState extends State<_LaptopConfigPickerSheet> {
  int? _selectedConfigId;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: BlocBuilder<LaptopFinderCubit, LaptopFinderState>(
        builder: (context, state) {
          final loaded = state is LaptopFinderLoaded ? state : null;
          final laptop =
              loaded?.selectedLaptopDetail ?? widget.initialLaptop;
          final configs = laptop.configurations;
          final effectiveSelectedId = _selectedConfigId ??
              (configs.isNotEmpty ? configs.first.id : null);

          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    laptop.displayName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose a configuration to generate a suitability report or check software compatibility.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (loaded?.isLoadingDetail == true && configs.isEmpty)
                    const Padding(
                      padding: EdgeInsetsDirectional.symmetric(vertical: 32),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryCyan,
                        ),
                      ),
                    )
                  else if (loaded?.detailError != null && configs.isEmpty)
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.symmetric(vertical: 20),
                      child: Text(
                        loaded!.detailError!,
                        style: const TextStyle(color: AppColors.stateError),
                      ),
                    )
                  else if (configs.isEmpty)
                    const Padding(
                      padding: EdgeInsetsDirectional.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No configurations available for this laptop.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: configs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final cfg = configs[index];
                          final isSelected = effectiveSelectedId == cfg.id;
                          return InkWell(
                            onTap: () =>
                                setState(() => _selectedConfigId = cfg.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsetsDirectional.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryCyan.withAlpha(20)
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryCyan
                                      : AppColors.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: isSelected
                                        ? AppColors.primaryCyan
                                        : AppColors.textMuted,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cfg.displayLabel,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Wrap(
                                          spacing: 8,
                                          children: [
                                            if (cfg.gpuTgpW != null)
                                              Text(
                                                'TGP ${cfg.gpuTgpW}W',
                                                style: const TextStyle(
                                                  color: AppColors.primaryCyan,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            if (cfg.sku != null)
                                              Text(
                                                'SKU: ${cfg.sku}',
                                                style: const TextStyle(
                                                  color: AppColors.textMuted,
                                                  fontSize: 11,
                                                ),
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
                        },
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: effectiveSelectedId == null
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                  context.push(
                                    '/can-i-run',
                                    extra: {
                                      'laptopConfigurationId':
                                          effectiveSelectedId,
                                      'targetLabel': laptop.displayName,
                                    },
                                  );
                                },
                          icon: const Icon(Icons.videogame_asset_outlined,
                              size: 18),
                          label: const Text('Can I Run It?'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side:
                                const BorderSide(color: AppColors.borderSubtle),
                            padding: const EdgeInsetsDirectional.symmetric(
                                vertical: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: effectiveSelectedId == null
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                  context.push(
                                    '/smart-builder/report',
                                    extra: {
                                      'laptopConfigurationId':
                                          effectiveSelectedId,
                                    },
                                  );
                                },
                          icon: const Icon(Icons.analytics_outlined, size: 18),
                          label: const Text('Generate Report'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryCyan,
                            foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsetsDirectional.symmetric(
                                vertical: 13),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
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
