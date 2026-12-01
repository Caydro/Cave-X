import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  final int id;
  final int dealId;
  final int reviewerId;
  final int revieweeId;
  final String? reviewerName;
  final int rating;
  final String? comment;
  final List<String> tags;
  final DateTime? publishedAt;
  final DateTime createdAt;

  const ReviewEntity({
    required this.id,
    required this.dealId,
    required this.reviewerId,
    required this.revieweeId,
    this.reviewerName,
    required this.rating,
    this.comment,
    this.tags = const [],
    this.publishedAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        dealId,
        reviewerId,
        revieweeId,
        reviewerName,
        rating,
        comment,
        tags,
        publishedAt,
        createdAt,
      ];
}
