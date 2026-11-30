import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  final CatalogRepository repository;

  CatalogCubit({required this.repository}) : super(CatalogInitial());

  @override
  void emit(CatalogState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> fetchHomeSections() async {
    emit(CatalogLoading());
    try {
      final sections = await repository.getHomeSections();
      emit(HomeSectionsLoaded(sections));
    } on Failure catch (e) {
      emit(CatalogError(e.message));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  Future<void> fetchCategories() async {
    emit(CatalogLoading());
    try {
      final categories = await repository.getCategories();
      emit(CategoriesLoaded(categories));
    } on Failure catch (e) {
      emit(CatalogError(e.message));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  Future<void> fetchProducts({
    int? categoryId,
    String? categorySlug,
    int? brandId,
    String? brandSlug,
    int? minPrice,
    int? maxPrice,
    bool? isFeatured,
    bool? isCaveOriginal,
    bool? inStock,
    String? sort,
    int page = 1,
    int perPage = 15,
    Map<String, String>? specs,
  }) async {
    emit(CatalogLoading());
    try {
      final result = await repository.getProducts(
        categoryId: categoryId,
        categorySlug: categorySlug,
        brandId: brandId,
        brandSlug: brandSlug,
        minPrice: minPrice,
        maxPrice: maxPrice,
        isFeatured: isFeatured,
        isCaveOriginal: isCaveOriginal,
        inStock: inStock,
        sort: sort,
        page: page,
        perPage: perPage,
        specs: specs,
      );

      emit(ProductListLoaded(
        products: result.products,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        total: result.total,
      ));
    } on Failure catch (e) {
      emit(CatalogError(e.message));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  Future<void> fetchProductDetail(String idOrSlug) async {
    emit(CatalogLoading());
    try {
      final product = await repository.getProductDetail(idOrSlug);
      emit(ProductDetailLoaded(product));
    } on Failure catch (e) {
      emit(CatalogError(e.message));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  Future<void> scanBarcode(String code) async {
    emit(CatalogLoading());
    try {
      final product = await repository.byBarcode(code);
      emit(ProductDetailLoaded(product));
    } on Failure catch (e) {
      emit(CatalogError(e.message));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }
}
