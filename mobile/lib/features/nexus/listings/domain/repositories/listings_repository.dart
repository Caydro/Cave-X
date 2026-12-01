import '../entities/listing_entity.dart';

abstract class ListingsRepository {
  Future<PaginatedListingsEntity> getListings({
    int page = 1,
    String? search,
    String? category,
    ListingCondition? condition,
    double? minPrice,
    double? maxPrice,
  });

  Future<ListingEntity> getListingDetail(int id);

  Future<ListingEntity> createListing({
    required String title,
    required String description,
    required double price,
    required String category,
    required ListingCondition condition,
    List<String> images = const [],
    String? location,
    bool isNegotiable = true,
  });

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
  });

  Future<void> deleteListing(int id);

  Future<List<ListingEntity>> getMyListings();

  Future<String> uploadListingImage(String filePath);
}
