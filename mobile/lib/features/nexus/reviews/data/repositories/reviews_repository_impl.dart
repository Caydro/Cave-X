import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/reviews_repository.dart';
import '../datasources/reviews_remote_datasource.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  final ReviewsRemoteDataSource remoteDataSource;

  ReviewsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ReviewEntity> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  }) =>
      remoteDataSource.submitReview(
        dealId,
        rating: rating,
        comment: comment,
        tags: tags,
      );

  @override
  Future<List<ReviewEntity>> fetchUserReviews(int userId) =>
      remoteDataSource.fetchUserReviews(userId);
}
