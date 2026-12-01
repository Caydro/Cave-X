import '../../domain/entities/review_entity.dart';

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.dealId,
    required super.reviewerId,
    required super.revieweeId,
    super.reviewerName,
    required super.rating,
    super.comment,
    super.tags,
    super.publishedAt,
    required super.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : const <String>[];
    final reviewer = json['reviewer'];
    final reviewerName = json['reviewer_name'] as String? ??
        (reviewer is Map<String, dynamic> ? reviewer['name'] as String? : null);

    return ReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dealId: (json['deal_id'] as num?)?.toInt() ?? 0,
      reviewerId: (json['reviewer_id'] as num?)?.toInt() ??
          (reviewer is Map<String, dynamic>
              ? (reviewer['id'] as num?)?.toInt() ?? 0
              : 0),
      revieweeId: (json['reviewee_id'] as num?)?.toInt() ?? 0,
      reviewerName: reviewerName,
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String?,
      tags: tags,
      publishedAt: DateTime.tryParse(json['published_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
