import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_sections_entity.dart';
import '../../domain/entities/product_entity.dart';

abstract class CatalogState extends Equatable {
  const CatalogState();

  @override
  List<Object?> get props => [];
}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class HomeSectionsLoaded extends CatalogState {
  final HomeSectionsEntity sections;

  const HomeSectionsLoaded(this.sections);

  @override
  List<Object?> get props => [sections];
}

class CategoriesLoaded extends CatalogState {
  final List<CategoryEntity> categories;

  const CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class ProductListLoaded extends CatalogState {
  final List<ProductEntity> products;
  final int currentPage;
  final int lastPage;
  final int total;

  const ProductListLoaded({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  @override
  List<Object?> get props => [products, currentPage, lastPage, total];
}

class ProductDetailLoaded extends CatalogState {
  final ProductEntity product;

  const ProductDetailLoaded(this.product);

  @override
  List<Object?> get props => [product];
}

class CatalogError extends CatalogState {
  final String message;

  const CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}
