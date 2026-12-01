import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';
import '../datasources/listings_remote_datasource.dart';

class ListingsRepositoryImpl implements ListingsRepository {
  final ListingsRemoteDataSource remoteDataSource;

  ListingsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedListingsEntity> getListings({
    int page = 1,
    String? search,
    String? category,
    ListingCondition? condition,
    double? minPrice,
    double? maxPrice,
  }) {
    return remoteDataSource.getListings(
      page: page,
      search: search,
      category: category,
      condition: condition,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  }

  @override
  Future<ListingEntity> getListingDetail(int id) {
    return remoteDataSource.getListingDetail(id);
  }

  @override
  Future<ListingEntity> createListing({
    required String title,
    required String description,
    required double price,
    required String category,
    required ListingCondition condition,
    List<String> images = const [],
    String? location,
    bool isNegotiable = true,
  }) {
    return remoteDataSource.createListing(
      title: title,
      description: description,
      price: price,
      category: category,
      condition: condition,
      images: images,
      location: location,
      isNegotiable: isNegotiable,
    );
  }

  @override
  Future<ListingEntity> updateListing(
    int id, {
    String? title,
    String? description,
    double? price,
    String? category,
    ListingCondition? condition,
    ListingStatus? status,
    List<String>? images,
    String? location,
    bool? isNegotiable,
  }) {
    return remoteDataSource.updateListing(
      id,
      title: title,
      description: description,
      price: price,
      category: category,
      condition: condition,
      status: status,
      images: images,
      location: location,
      isNegotiable: isNegotiable,
    );
  }

  @override
  Future<void> deleteListing(int id) {
    return remoteDataSource.deleteListing(id);
  }

  @override
  Future<List<ListingEntity>> getMyListings() {
    return remoteDataSource.getMyListings();
  }

  @override
  Future<String> uploadListingImage(String filePath) {
    return remoteDataSource.uploadListingImage(filePath);
  }
}
