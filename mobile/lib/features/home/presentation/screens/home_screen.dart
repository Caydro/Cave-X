import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cyber_snackbar.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../catalog/domain/entities/product_entity.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';
import '../../../catalog/presentation/cubit/catalog_state.dart';
import '../../../catalog/presentation/widgets/product_card.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final CatalogCubit _cubit;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = sl<CatalogCubit>()..fetchHomeSections();
  }

  @override
  void dispose() {
    _cubit.close();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryCyan,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'CAVE X',
                  style: TextStyle(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'HARDWARE',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          actions: [
            BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                final unread = context.read<NotificationsCubit>().unreadCount;
                return IconButton(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                    backgroundColor: AppColors.secondaryOrange,
                    child: const Icon(Icons.notifications_none_outlined),
                  ),
                  onPressed: () => context.push('/notifications'),
                );
              },
            ),
          ],
        ),
        body: RefreshIndicator(
          color: AppColors.primaryCyan,
          onRefresh: () => _cubit.fetchHomeSections(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Input with Barcode Action
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (query) {
                    if (query.trim().isNotEmpty) {
                      context.push('/catalog', extra: query.trim());
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Search GPUs, CPUs, Motherboards, Tools...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: AppColors.primaryCyan),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Barcode scanner active')),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // PC Builder Engine Callout Banner (Always accessible)
                _buildPcBuilderCallout(context),
                const SizedBox(height: 12),

                // Hardware Encyclopedia Callout Banner
                _buildHardwareEncyclopediaCallout(context),
                const SizedBox(height: 12),

                // Smart Builder & Suitability Advisor Callout
                _buildSmartBuilderCallout(context),
                const SizedBox(height: 12),

                // Phase 2 Quick Tools: Laptop Finder & Can I Run It?
                _buildPhase2ToolsRow(context),
                const SizedBox(height: 20),

                BlocBuilder<CatalogCubit, CatalogState>(
                  builder: (context, state) {
                    if (state is CatalogLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: CircularProgressIndicator(color: AppColors.primaryCyan),
                        ),
                      );
                    }

                    if (state is HomeSectionsLoaded) {
                      final sections = state.sections;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Flash Deals Banner
                          if (sections.flashDeals.isNotEmpty) ...[
                            _buildFlashDealCard(context, sections.flashDeals.first),
                            const SizedBox(height: 24),
                          ],

                          // 2. Categories Scroll
                          if (sections.categories.isNotEmpty) ...[
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'BROWSE HARDWARE',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 38,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: sections.categories.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cat = sections.categories[index];
                                  return ActionChip(
                                    label: Text(cat.name),
                                    onPressed: () => context.push('/catalog', extra: cat.slug),
                                    backgroundColor: AppColors.surfaceCard,
                                    side: const BorderSide(color: AppColors.borderSubtle),
                                    labelStyle: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          // 3. Top Sellers 2-Column Grid
                          if (sections.topSellers.isNotEmpty) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'TOP SELLERS',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.push('/catalog'),
                                  child: const Text(
                                    'View All',
                                    style: TextStyle(
                                      color: AppColors.primaryCyan,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: sections.topSellers.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                              itemBuilder: (context, index) {
                                final product = sections.topSellers[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () => context.push('/product/${product.slug}'),
                                  onAddToCart: () {
                                    context.read<CartCubit>().addToCart(productId: product.id, quantity: 1);
                                    CyberSnackBar.showSuccess(
                                      context: context,
                                      title: 'Added to Cart',
                                      subtitle: product.name,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 28),
                          ],

                          // 5. Cave X Originals Line
                          if (sections.caveOriginals.isNotEmpty) ...[
                            const Row(
                              children: [
                                Icon(Icons.verified, color: AppColors.primaryCyan, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'CAVE X ORIGINALS',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryCyan,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: sections.caveOriginals.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                              itemBuilder: (context, index) {
                                final product = sections.caveOriginals[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () => context.push('/product/${product.slug}'),
                                  onAddToCart: () {
                                    context.read<CartCubit>().addToCart(productId: product.id, quantity: 1);
                                    CyberSnackBar.showSuccess(
                                      context: context,
                                      title: 'Added to Cart',
                                      subtitle: product.name,
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ],
                      );
                    }

                    if (state is CatalogError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.cloud_off, size: 48, color: AppColors.textSecondary),
                              const SizedBox(height: 12),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _cubit.fetchHomeSections(),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry Connection'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlashDealCard(BuildContext context, ProductEntity product) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.slug}'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.secondaryOrange.withAlpha(90), width: 1),
          gradient: LinearGradient(
            colors: [
              AppColors.surfaceCard,
              AppColors.secondaryOrange.withAlpha(25),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryOrange,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'FLASH DEAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.timer_outlined, color: AppColors.secondaryOrange, size: 16),
                const SizedBox(width: 4),
                const Text(
                  '04:32:18',
                  style: TextStyle(
                    color: AppColors.secondaryOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              product.description ?? 'High-performance enthusiast component',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'EGP ${product.priceInEgp.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryCyan,
                  ),
                ),
                if (product.hasDiscount) ...[
                  const SizedBox(width: 8),
                  Text(
                    'EGP ${product.basePriceInEgp.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPcBuilderCallout(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/pc-builder'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primaryCyan.withAlpha(90)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.memory, color: AppColors.primaryCyan, size: 28),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PC BUILDER ENGINE',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryCyan,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Automatic socket, cooler & wattage compatibility checks',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primaryCyan),
          ],
        ),
      ),
    );
  }

  Widget _buildHardwareEncyclopediaCallout(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/hardware-explorer'),
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: AppColors.primaryCyan,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HARDWARE ENCYCLOPEDIA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Browse specs, benchmarks & lineage for CPUs, GPUs & more',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartBuilderCallout(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/smart-builder'),
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primaryCyan.withAlpha(80)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: AppColors.primaryCyan,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SMART PC BUILDER & REPORT',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Compatibility check, workload scores, bottlenecks & upgrades',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primaryCyan),
          ],
        ),
      ),
    );
  }

  Widget _buildPhase2ToolsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickToolCard(
            context: context,
            icon: Icons.laptop_mac,
            title: 'Laptop Finder',
            subtitle: 'Compare mobile rigs',
            onTap: () => context.push('/laptop-finder'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickToolCard(
            context: context,
            icon: Icons.videogame_asset_outlined,
            title: 'Can I Run It?',
            subtitle: 'Games & app check',
            onTap: () => context.push('/can-i-run'),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickToolCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primaryCyan, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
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
