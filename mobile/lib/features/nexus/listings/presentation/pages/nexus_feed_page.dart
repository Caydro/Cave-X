import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../cubit/listings_feed_cubit.dart';
import '../cubit/listings_feed_state.dart';
import '../widgets/listing_card.dart';

class NexusFeedPage extends StatelessWidget {
  const NexusFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ListingsFeedCubit>()..fetchListings(),
      child: const _NexusFeedView(),
    );
  }
}

class _NexusFeedView extends StatefulWidget {
  const _NexusFeedView();

  @override
  State<_NexusFeedView> createState() => _NexusFeedViewState();
}

class _NexusFeedViewState extends State<_NexusFeedView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  static const _categories = [
    'All',
    'GPU',
    'CPU',
    'Motherboard',
    'RAM',
    'Storage',
    'PSU',
    'Case',
    'Cooling',
    'Peripherals',
  ];

  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ListingsFeedCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        title: const Row(
          children: [
            Icon(Icons.hub_outlined, color: AppColors.primaryCyan, size: 22),
            SizedBox(width: 8),
            Text(
              'NEXUS P2P',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            icon: const Icon(Icons.chat_bubble_outline,
                color: AppColors.primaryCyan),
            onPressed: () => context.push('/nexus/inbox'),
          ),
          IconButton(
            tooltip: 'My Listings',
            icon: const Icon(Icons.inventory_2_outlined,
                color: AppColors.textPrimary),
            onPressed: () => context.push('/nexus/my-listings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryCyan,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text(
          'Sell Gear',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () async {
          final created = await context.push<bool>('/nexus/create');
          if (created == true && context.mounted) {
            context.read<ListingsFeedCubit>().fetchListings();
          }
        },
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            color: AppColors.surfaceBase,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search GPUs, CPUs, RAM...',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppColors.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              context
                                  .read<ListingsFeedCubit>()
                                  .fetchListings(search: '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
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
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (value) {
                    context
                        .read<ListingsFeedCubit>()
                        .fetchListings(search: value);
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                          context
                              .read<ListingsFeedCubit>()
                              .fetchListings(category: cat);
                        },
                        selectedColor: AppColors.primaryContainer,
                        backgroundColor: AppColors.surfaceCard,
                        labelStyle: TextStyle(
                          color: selected
                              ? AppColors.primaryCyan
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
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
              ],
            ),
          ),

          // Feed Body
          Expanded(
            child: BlocBuilder<ListingsFeedCubit, ListingsFeedState>(
              builder: (context, state) {
                if (state is ListingsFeedLoading ||
                    state is ListingsFeedInitial) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryCyan,
                    ),
                  );
                }

                if (state is ListingsFeedError) {
                  return _ErrorView(
                    message: state.message,
                    onRetry: () =>
                        context.read<ListingsFeedCubit>().fetchListings(),
                  );
                }

                if (state is ListingsFeedEmpty) {
                  return _EmptyView(
                    onReset: () {
                      _searchController.clear();
                      setState(() => _selectedCategory = 'All');
                      context
                          .read<ListingsFeedCubit>()
                          .fetchListings(resetFilters: true);
                    },
                  );
                }

                if (state is ListingsFeedLoaded) {
                  return RefreshIndicator(
                    color: AppColors.primaryCyan,
                    backgroundColor: AppColors.surfaceCard,
                    onRefresh: () =>
                        context.read<ListingsFeedCubit>().fetchListings(),
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: state.listings.length +
                          (state.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.listings.length) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryCyan,
                            ),
                          );
                        }
                        final listing = state.listings[index];
                        return ListingCard(
                          listing: listing,
                          onTap: () =>
                              context.push('/nexus/listings/${listing.id}'),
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
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyView({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded,
                size: 56, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text(
              'No listings found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try adjusting your search or category filters.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryCyan,
                side: const BorderSide(color: AppColors.primaryCyan),
              ),
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 52, color: AppColors.stateError),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryCyan,
                foregroundColor: AppColors.onPrimary,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
