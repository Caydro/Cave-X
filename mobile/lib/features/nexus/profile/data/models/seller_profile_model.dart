import '../../../listings/data/models/listing_model.dart';
import '../../../reviews/data/models/review_model.dart';
import '../../domain/entities/seller_profile_entity.dart';

class SellerProfileModel extends SellerProfileEntity {
  const SellerProfileModel({
    required super.id,
    required super.name,
    super.avatarUrl,
    super.rating,
    super.reviewsCount,
    super.completedDealsCount,
    super.memberSince,
    super.isBlocked,
    super.activeListings,
    super.reviews,
  });

  factory SellerProfileModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    final rawListings = json['active_listings'] ?? json['listings'];
    final listings = rawListings is List
        ? rawListings
            .whereType<Map<String, dynamic>>()
            .map(ListingModel.fromJson)
            .toList()
        : const <ListingModel>[];

    final rawReviews = json['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
            .whereType<Map<String, dynamic>>()
            .map(ReviewModel.fromJson)
            .toList()
        : const <ReviewModel>[];

    return SellerProfileModel(
      id: (userJson['id'] as num?)?.toInt() ?? 0,
      name: userJson['name'] as String? ?? 'Nexus Seller',
      avatarUrl: userJson['avatar_url'] as String?,
      rating: _parseDouble(
        json['rating'] ?? json['average_rating'] ?? userJson['rating'],
      ),
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? reviews.length,
      completedDealsCount: (json['completed_deals_count'] as num?)?.toInt() ??
          (json['completed_trades'] as num?)?.toInt() ??
          (userJson['completed_deals_count'] as num?)?.toInt() ??
          0,
      memberSince: DateTime.tryParse(
        (userJson['created_at'] ?? json['member_since'])?.toString() ?? '',
      ),
      isBlocked: json['is_blocked'] as bool? ?? false,
      activeListings: listings,
      reviews: reviews,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
