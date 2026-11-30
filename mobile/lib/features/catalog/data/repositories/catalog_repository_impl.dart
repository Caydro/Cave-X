import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/brand_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/home_sections_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource remoteDataSource;

  CatalogRepositoryImpl({required this.remoteDataSource});

  @override
  Future<HomeSectionsEntity> getHomeSections() async {
    try {
      return await remoteDataSource.getHomeSections();
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    try {
      return await remoteDataSource.getCategories();
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<BrandEntity>> getBrands() async {
    try {
      return await remoteDataSource.getBrands();
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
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
  }) async {
    try {
      return await remoteDataSource.getProducts(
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
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ProductEntity> getProductDetail(String idOrSlug) async {
    try {
      return await remoteDataSource.getProductDetail(idOrSlug);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ProductEntity> byBarcode(String code) async {
    try {
      return await remoteDataSource.byBarcode(code);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<({List<ProductEntity> products, int total})> search(String query, {int page = 1}) async {
    try {
      return await remoteDataSource.search(query, page: page);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<ProductEntity>> getSuggestions(String query) async {
    try {
      return await remoteDataSource.getSuggestions(query);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, e.statusCode);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
