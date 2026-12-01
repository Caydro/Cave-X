import '../entities/review_entity.dart';

abstract class ReviewsRepository {
  Future<ReviewEntity> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  });

  Future<List<ReviewEntity>> fetchUserReviews(int userId);
}
