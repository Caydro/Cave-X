import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../cubit/compatible_picker_cubit.dart';
import '../cubit/compatible_picker_state.dart';
import 'smart_builder_ui_helper.dart';

class CompatiblePartPickerSheet extends StatefulWidget {
  final String slotCode;
  final String slotTitle;
  final List<int> compatibleWithIds;
  final ValueChanged<HardwareComponentEntity> onSelected;

  const CompatiblePartPickerSheet({
    super.key,
    required this.slotCode,
    required this.slotTitle,
    required this.compatibleWithIds,
    required this.onSelected,
  });

  @override
  State<CompatiblePartPickerSheet> createState() =>
      _CompatiblePartPickerSheetState();
}

class _CompatiblePartPickerSheetState extends State<CompatiblePartPickerSheet> {
  late final CompatiblePickerCubit _cubit;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _cubit = sl<CompatiblePickerCubit>()
      ..loadInitial(
        typeCode: widget.slotCode,
        compatibleWithIds: widget.compatibleWithIds,
      );
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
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
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, sheetController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceBase,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top: BorderSide(color: AppColors.borderSubtle),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select ${widget.slotTitle}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (widget.compatibleWithIds.isNotEmpty)
                              const Text(
                                'Filtered for compatibility with selected parts',
                                style: TextStyle(
                                  color: AppColors.primaryCyan,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.sort,
                          color: AppColors.textSecondary,
                        ),
                        color: AppColors.surfaceElevated,
                        onSelected: _cubit.setSort,
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'newest', child: Text('Newest')),
                          PopupMenuItem(
                              value: 'msrp_asc', child: Text('Price: Low-High')),
                          PopupMenuItem(
                              value: 'msrp_desc', child: Text('Price: High-Low')),
                          PopupMenuItem(
                              value: 'name_asc', child: Text('Name: A-Z')),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _cubit.onSearchChanged,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search ${widget.slotTitle}...',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      contentPadding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 14,
                        vertical: 12,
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
                ),
                Expanded(
                  child:
                      BlocBuilder<CompatiblePickerCubit, CompatiblePickerState>(
                    builder: (context, state) {
                      if (state is CompatiblePickerLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryCyan,
                          ),
                        );
                      }

                      if (state is CompatiblePickerError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppColors.stateError,
                                  size: 40,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  state.message,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => _cubit.loadInitial(
                                    typeCode: widget.slotCode,
                                    compatibleWithIds: widget.compatibleWithIds,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (state is CompatiblePickerEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(24),
                            child: Text(
                              state.searchQuery.isNotEmpty
                                  ? 'No compatible parts matching "${state.searchQuery}".'
                                  : 'No compatible parts found for this slot.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }

                      if (state is CompatiblePickerLoaded) {
                        return ListView.separated(
                          controller: _scrollController,
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            0,
                            16,
                            24,
                          ),
                          itemCount:
                              state.items.length + (state.isLoadingMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            if (index >= state.items.length) {
                              return const Padding(
                                padding: EdgeInsetsDirectional.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primaryCyan,
                                  ),
                                ),
                              );
                            }

                            final item = state.items[index];
                            final headline =
                                item.listSummary.headlineScore?.score;
                            final specsPreview = item.listSummary.specs.entries
                                .take(3)
                                .map((e) => '${e.value}')
                                .join(' • ');

                            return InkWell(
                              onTap: () {
                                widget.onSelected(item);
                                Navigator.of(context).pop();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsetsDirectional.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.borderSubtle,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (item.manufacturerName != null)
                                            Text(
                                              item.manufacturerName!
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                color: AppColors.primaryCyan,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.displayName,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          if (specsPreview.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              specsPreview,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          SmartBuilderUiHelper.formatUsdCents(
                                            item.msrpUsdCents,
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (headline != null) ...[
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsetsDirectional
                                                .symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryCyan
                                                  .withAlpha(25),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${headline.toStringAsFixed(0)} pts',
                                              style: const TextStyle(
                                                color: AppColors.primaryCyan,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
