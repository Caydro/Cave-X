import '../../../../../core/network/api_client.dart';
import '../models/review_model.dart';

abstract class ReviewsRemoteDataSource {
  Future<ReviewModel> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  });

  Future<List<ReviewModel>> fetchUserReviews(int userId);
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  final ApiClient apiClient;

  ReviewsRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic> _unwrapMap(Map<String, dynamic>? body) {
    if (body == null) return <String, dynamic>{};
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return body;
  }

  List<dynamic> _unwrapList(Map<String, dynamic>? body) {
    if (body == null) return const [];
    final data = body['data'];
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      if (data['reviews'] is List) return data['reviews'] as List;
      if (data['items'] is List) return data['items'] as List;
    }
    return const [];
  }

  @override
  Future<ReviewModel> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/reviews',
      data: {
        'rating': rating,
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
        if (tags.isNotEmpty) 'tags': tags,
      },
    );
    final data = _unwrapMap(response.data);
    final reviewJson = data['review'] is Map<String, dynamic>
        ? data['review'] as Map<String, dynamic>
        : data;
    return ReviewModel.fromJson(reviewJson);
  }

  @override
  Future<List<ReviewModel>> fetchUserReviews(int userId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/users/$userId/reviews',
    );
    final list = _unwrapList(response.data);
    return list
        .whereType<Map<String, dynamic>>()
        .map(ReviewModel.fromJson)
        .toList();
  }
}
