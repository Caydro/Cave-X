import '../../../../core/network/api_client.dart';
import '../models/brand_model.dart';
import '../models/category_model.dart';
import '../models/home_sections_model.dart';
import '../models/product_model.dart';

abstract class CatalogRemoteDataSource {
  Future<HomeSectionsModel> getHomeSections();
  Future<List<CategoryModel>> getCategories();
  Future<List<BrandModel>> getBrands();
  Future<({List<ProductModel> products, int currentPage, int lastPage, int total})> getProducts({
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
  Future<ProductModel> getProductDetail(String idOrSlug);
  Future<ProductModel> byBarcode(String code);
  Future<({List<ProductModel> products, int total})> search(String query, {int page = 1});
  Future<List<ProductModel>> getSuggestions(String query);
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  final ApiClient apiClient;

  CatalogRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<HomeSectionsModel> getHomeSections() async {
    final response = await apiClient.get<Map<String, dynamic>>('/home/sections');
    final data = response.data?['data'] as Map<String, dynamic>;
    return HomeSectionsModel.fromJson(data);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await apiClient.get<Map<String, dynamic>>('/categories');
    final list = response.data?['data'] as List<dynamic>? ?? [];
    return list.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<BrandModel>> getBrands() async {
    final response = await apiClient.get<Map<String, dynamic>>('/brands');
    final list = response.data?['data'] as List<dynamic>? ?? [];
    return list.map((e) => BrandModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<({List<ProductModel> products, int currentPage, int lastPage, int total})> getProducts({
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
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (categoryId != null) 'category_id': categoryId,
      if (categorySlug != null) 'category_slug': categorySlug,
      if (brandId != null) 'brand_id': brandId,
      if (brandSlug != null) 'brand_slug': brandSlug,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (isFeatured != null) 'is_featured': isFeatured,
      if (isCaveOriginal != null) 'is_cave_original': isCaveOriginal,
      if (inStock != null) 'in_stock': inStock,
      if (sort != null) 'sort': sort,
    };

    if (specs != null) {
      specs.forEach((k, v) => queryParams['specs[$k]'] = v);
    }

    final response = await apiClient.get<Map<String, dynamic>>(
      '/products',
      queryParameters: queryParams,
    );

    final dataList = response.data?['data'] as List<dynamic>? ?? [];
    final meta = response.data?['meta'] as Map<String, dynamic>? ?? {};

    final products = dataList
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return (
      products: products,
      currentPage: meta['current_page'] as int? ?? 1,
      lastPage: meta['last_page'] as int? ?? 1,
      total: meta['total'] as int? ?? products.length,
    );
  }

  @override
  Future<ProductModel> getProductDetail(String idOrSlug) async {
    final response = await apiClient.get<Map<String, dynamic>>('/products/$idOrSlug');
    final data = response.data?['data'] as Map<String, dynamic>;
    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> byBarcode(String code) async {
    final response = await apiClient.get<Map<String, dynamic>>('/products/by-barcode/$code');
    final data = response.data?['data'] as Map<String, dynamic>;
    return ProductModel.fromJson(data);
  }

  @override
  Future<({List<ProductModel> products, int total})> search(String query, {int page = 1}) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/search',
      queryParameters: {'q': query, 'page': page},
    );

    final data = response.data?['data'] as Map<String, dynamic>? ?? {};
    final itemsList = data['items'] as List<dynamic>? ?? [];
    final meta = response.data?['meta'] as Map<String, dynamic>? ?? {};

    final products = itemsList
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return (
      products: products,
      total: meta['total'] as int? ?? products.length,
    );
  }

  @override
  Future<List<ProductModel>> getSuggestions(String query) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/search/suggestions',
      queryParameters: {'q': query},
    );

    final data = response.data?['data'] as Map<String, dynamic>? ?? {};
    final productsList = data['products'] as List<dynamic>? ?? [];

    return productsList
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
