import 'package:equatable/equatable.dart';
import '../../../listings/domain/entities/listing_entity.dart';
import '../../../reviews/domain/entities/review_entity.dart';

enum ReportReason {
  scam('scam', 'Scam or Fraud'),
  fakeItem('fake_item', 'Counterfeit / Fake Item'),
  prohibitedItem('prohibited_item', 'Prohibited Item'),
  harassment('harassment', 'Harassment or Abuse'),
  other('other', 'Other');

  final String value;
  final String label;

  const ReportReason(this.value, this.label);
}

class SellerProfileEntity extends Equatable {
  final int id;
  final String name;
  final String? avatarUrl;
  final double rating;
  final int reviewsCount;
  final int completedDealsCount;
  final DateTime? memberSince;
  final bool isBlocked;
  final List<ListingEntity> activeListings;
  final List<ReviewEntity> reviews;

  const SellerProfileEntity({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.completedDealsCount = 0,
    this.memberSince,
    this.isBlocked = false,
    this.activeListings = const [],
    this.reviews = const [],
  });

  SellerProfileEntity copyWith({
    bool? isBlocked,
    List<ReviewEntity>? reviews,
  }) {
    return SellerProfileEntity(
      id: id,
      name: name,
      avatarUrl: avatarUrl,
      rating: rating,
      reviewsCount: reviewsCount,
      completedDealsCount: completedDealsCount,
      memberSince: memberSince,
      isBlocked: isBlocked ?? this.isBlocked,
      activeListings: activeListings,
      reviews: reviews ?? this.reviews,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        avatarUrl,
        rating,
        reviewsCount,
        completedDealsCount,
        memberSince,
        isBlocked,
        activeListings,
        reviews,
      ];
}
