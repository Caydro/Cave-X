import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';

import '../../domain/entities/hardware_component_entity.dart';
import '../../domain/entities/hardware_facets_entity.dart';
import '../../domain/entities/hardware_type_entity.dart';
import '../cubit/hardware_explorer_cubit.dart';
import '../cubit/hardware_explorer_state.dart';
import '../widgets/hardware_compare_sheet.dart';
import '../widgets/hardware_component_card.dart';
import '../widgets/hardware_filter_sheet.dart';
import '../widgets/hardware_ui_helper.dart';

class HardwareExplorerPage extends StatefulWidget {
  final String? initialType;

  const HardwareExplorerPage({super.key, this.initialType});

  @override
  State<HardwareExplorerPage> createState() => _HardwareExplorerPageState();
}

class _HardwareExplorerPageState extends State<HardwareExplorerPage> {
  late final HardwareExplorerCubit _cubit;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  static const List<({String key, String label})> _sortOptions = [
    (key: 'newest', label: 'Newest'),
    (key: 'score_desc', label: 'Top Rated'),
    (key: 'name_asc', label: 'Name A–Z'),
    (key: 'msrp_asc', label: 'MSRP Low'),
  ];

  @override
  void initState() {
    super.initState();
    _cubit = sl<HardwareExplorerCubit>()
      ..loadInitial(initialType: widget.initialType);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 280;
    if (_scrollController.position.pixels >= threshold) {
      _cubit.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<HardwareExplorerCubit, HardwareExplorerState>(
        builder: (context, state) {
          final types = _resolveTypes(state);
          final activeType = _resolveActiveType(state);
          final selectedCompare = _resolveCompare(state);

          return Scaffold(
            backgroundColor: AppColors.canvas,
            appBar: AppBar(
              backgroundColor: AppColors.surfaceBase,
              elevation: 0,
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HARDWARE ENCYCLOPEDIA',
                    style: TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Cave X Explorer',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              actions: [
                _buildFilterButton(context, state),
              ],
            ),
            body: Column(
              children: [
                // Type Tabs
                _buildTypeTabs(types, activeType),

                // Search Bar + Sort Chips
                Container(
                  color: AppColors.surfaceBase,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: _cubit.onSearchChanged,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText:
                              'Search ${activeType.toUpperCase()} models, sockets, codenames...',
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: AppColors.textSecondary,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    _cubit.onSearchChanged('');
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surfaceCard,
                          contentPadding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.primaryCyan),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSortChips(state),
                    ],
                  ),
                ),

                // Main Content
                Expanded(
                  child: _buildBody(context, state),
                ),
              ],
            ),
            bottomNavigationBar: selectedCompare.isNotEmpty
                ? _buildCompareBar(context, selectedCompare)
                : null,
          );
        },
      ),
    );
  }

  List<HardwareTypeEntity> _resolveTypes(HardwareExplorerState state) {
    if (state is HardwareExplorerLoading && state.types.isNotEmpty) {
      return state.types;
    }
    if (state is HardwareExplorerLoaded && state.types.isNotEmpty) {
      return state.types;
    }
    if (state is HardwareExplorerEmpty && state.types.isNotEmpty) {
      return state.types;
    }
    if (state is HardwareExplorerError && state.types.isNotEmpty) {
      return state.types;
    }
    return HardwareExplorerCubit.defaultTypes;
  }

  String _resolveActiveType(HardwareExplorerState state) {
    if (state is HardwareExplorerLoading) return state.activeTypeCode;
    if (state is HardwareExplorerLoaded) return state.activeTypeCode;
    if (state is HardwareExplorerEmpty) return state.activeTypeCode;
    if (state is HardwareExplorerError) return state.activeTypeCode;
    return _cubit.activeTypeCode;
  }

  List<HardwareComponentEntity> _resolveCompare(HardwareExplorerState state) {
    if (state is HardwareExplorerLoaded) return state.selectedForCompare;
    if (state is HardwareExplorerEmpty) return state.selectedForCompare;
    return _cubit.selectedForCompare;
  }

  Widget _buildFilterButton(BuildContext context, HardwareExplorerState state) {
    final activeCount =
        state is HardwareExplorerLoaded ? state.activeFilterCount : 0;
    final facets = state is HardwareExplorerLoaded
        ? state.facets
        : (state is HardwareExplorerEmpty
            ? state.facets
            : const HardwareFacetsEntity());

    return IconButton(
      tooltip: 'Filters',
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => HardwareFilterSheet(
            facets: facets,
            selectedYear: _cubit.releaseYear,
            selectedManufacturerId: _cubit.manufacturerId,
            selectedSegment: _cubit.segment,
            onApply: ({releaseYear, manufacturerId, segment}) {
              _cubit.applyFilters(
                releaseYear: releaseYear,
                manufacturerId: manufacturerId,
                segment: segment,
              );
            },
            onClear: _cubit.clearFilters,
          ),
        );
      },
      icon: Badge(
        isLabelVisible: activeCount > 0,
        label: Text(
          '$activeCount',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primaryCyan,
        textColor: AppColors.onPrimary,
        child: const Icon(Icons.tune, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildTypeTabs(List<HardwareTypeEntity> types, String activeType) {
    return Container(
      height: 52,
      color: AppColors.surfaceBase,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 8),
        itemCount: types.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final type = types[index];
          final isSelected = type.code == activeType;
          return GestureDetector(
            onTap: () => _cubit.selectType(type.code),
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryCyan.withValues(alpha: 0.16)
                    : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryCyan
                      : AppColors.borderSubtle,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    HardwareUiHelper.iconForType(type.code),
                    size: 16,
                    color: isSelected
                        ? AppColors.primaryCyan
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    type.count > 0 ? '${type.name} (${type.count})' : type.name,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primaryCyan
                          : AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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

  Widget _buildSortChips(HardwareExplorerState state) {
    final activeSort = state is HardwareExplorerLoaded
        ? state.sort
        : (state is HardwareExplorerEmpty ? state.sort : _cubit.sort);

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _sortOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final opt = _sortOptions[index];
          final selected = opt.key == activeSort;
          return ChoiceChip(
            label: Text(opt.label),
            selected: selected,
            visualDensity: VisualDensity.compact,
            selectedColor: AppColors.primaryCyan.withValues(alpha: 0.2),
            backgroundColor: AppColors.surfaceCard,
            labelStyle: TextStyle(
              color: selected ? AppColors.primaryCyan : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide(
              color: selected ? AppColors.primaryCyan : AppColors.borderSubtle,
            ),
            onSelected: (_) => _cubit.setSort(opt.key),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, HardwareExplorerState state) {
    if (state is HardwareExplorerInitial || state is HardwareExplorerLoading) {
      return _buildSkeletonList();
    }

    if (state is HardwareExplorerError) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 52,
                color: AppColors.stateError,
              ),
              const SizedBox(height: 12),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _cubit.retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state is HardwareExplorerEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.memory_outlined,
                size: 54,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              const Text(
                'No matching hardware found',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Try adjusting your search query or clearing active filters.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              if (state.hasActiveFilters || state.searchQuery.isNotEmpty) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    _searchController.clear();
                    _cubit.onSearchChanged('');
                    _cubit.clearFilters();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryCyan,
                    side: const BorderSide(color: AppColors.primaryCyan),
                  ),
                  child: const Text('Reset Search & Filters'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (state is HardwareExplorerLoaded) {
      return RefreshIndicator(
        color: AppColors.primaryCyan,
        onRefresh: _cubit.retry,
        child: ListView.separated(
          controller: _scrollController,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
          itemCount: state.components.length + (state.isLoadingMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index >= state.components.length) {
              return const Padding(
                padding: EdgeInsetsDirectional.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryCyan,
                    strokeWidth: 2.5,
                  ),
                ),
              );
            }

            final item = state.components[index];
            final isSelected =
                state.selectedForCompare.any((c) => c.id == item.id);

            return HardwareComponentCard(
              component: item,
              isSelectedForCompare: isSelected,
              onTap: () => context.push(
                '/hardware/${item.typeCode}/${item.slug}',
              ),
              onToggleCompare: () => _cubit.toggleCompareSelection(item),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSkeletonList() {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 132,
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
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 100,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 220,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompareBar(
    BuildContext context,
    List<HardwareComponentEntity> selected,
  ) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        border: Border(top: BorderSide(color: AppColors.primaryCyan, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                selected.length < 2
                    ? '${selected.length} selected — pick 1 more to compare'
                    : '${selected.length} components selected for comparison',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: _cubit.clearCompareSelection,
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: selected.length >= 2
                  ? () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) =>
                            HardwareCompareSheet(components: selected),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryCyan,
                foregroundColor: AppColors.onPrimary,
                minimumSize: const Size(88, 40),
              ),
              child: const Text(
                'Compare',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
