import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cyber_snackbar.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/product_card.dart';

class CatalogScreen extends StatefulWidget {
  final String? initialCategoryOrQuery;

  const CatalogScreen({super.key, this.initialCategoryOrQuery});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final CatalogCubit _cubit;
  String? _selectedCategory;
  String _selectedSort = 'newest';
  bool _onlyInStock = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategoryOrQuery;
    _cubit = sl<CatalogCubit>()
      ..fetchProducts(
        categorySlug: _selectedCategory,
        sort: _selectedSort,
        inStock: _onlyInStock ? true : null,
      );
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _applyFilters({String? sort, bool? inStock}) {
    if (sort != null) _selectedSort = sort;
    if (inStock != null) _onlyInStock = inStock;

    _cubit.fetchProducts(
      categorySlug: _selectedCategory,
      sort: _selectedSort,
      inStock: _onlyInStock ? true : null,
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (modalContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Sort Products',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                const Divider(color: AppColors.borderSubtle),
                _buildSortOption('Newest Arrivals', 'newest', modalContext),
                _buildSortOption('Price: Low to High', 'price_asc', modalContext),
                _buildSortOption('Price: High to Low', 'price_desc', modalContext),
                _buildSortOption('Most Popular', 'popular', modalContext),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String title, String value, BuildContext modalContext) {
    final isSelected = _selectedSort == value;
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppColors.primaryCyan : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryCyan) : null,
      onTap: () {
        Navigator.pop(modalContext);
        _applyFilters(sort: value);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Components Catalog'),
          actions: [
            IconButton(
              icon: const Icon(Icons.sort),
              onPressed: _showSortBottomSheet,
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Pills Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surfaceBase,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('In Stock Only'),
                    selected: _onlyInStock,
                    onSelected: (val) => _applyFilters(inStock: val),
                    backgroundColor: AppColors.surfaceCard,
                    selectedColor: AppColors.primaryCyan.withAlpha(40),
                    labelStyle: TextStyle(
                      color: _onlyInStock ? AppColors.primaryCyan : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: _onlyInStock ? AppColors.primaryCyan : AppColors.borderSubtle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 14, color: AppColors.primaryCyan),
                    label: const Text('Filters'),
                    backgroundColor: AppColors.surfaceCard,
                    labelStyle: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    side: const BorderSide(color: AppColors.borderSubtle),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Filter bottom sheet active')),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Products Grid
            Expanded(
              child: BlocBuilder<CatalogCubit, CatalogState>(
                builder: (context, state) {
                  if (state is CatalogLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryCyan),
                    );
                  }

                  if (state is CatalogError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(state.message, style: const TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _applyFilters(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is ProductListLoaded) {
                    final products = state.products;

                    if (products.isEmpty) {
                      return const Center(
                        child: Text(
                          'No components match your selected criteria.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: AppColors.primaryCyan,
                      onRefresh: () async => _applyFilters(),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: products.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                        itemBuilder: (context, index) {
                          final product = products[index];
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
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
