import '../../domain/entities/brand_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_sections_entity.dart';
import '../../domain/entities/product_entity.dart';

abstract class CatalogRepository {
  Future<HomeSectionsEntity> getHomeSections();
  Future<List<CategoryEntity>> getCategories();
  Future<List<BrandEntity>> getBrands();
  Future<({List<ProductEntity> products, int currentPage, int lastPage, int total})> getProducts({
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
  });
  Future<ProductEntity> getProductDetail(String idOrSlug);
  Future<ProductEntity> byBarcode(String code);
  Future<({List<ProductEntity> products, int total})> search(String query, {int page = 1});
  Future<List<ProductEntity>> getSuggestions(String query);
}
