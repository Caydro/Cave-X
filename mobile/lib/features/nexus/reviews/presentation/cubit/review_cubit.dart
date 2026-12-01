import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/reviews_repository.dart';

abstract class ReviewState extends Equatable {
  const ReviewState();

  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {
  const ReviewInitial();
}

class ReviewLoading extends ReviewState {
  const ReviewLoading();
}

class ReviewsLoaded extends ReviewState {
  final List<ReviewEntity> reviews;

  const ReviewsLoaded(this.reviews);

  @override
  List<Object?> get props => [reviews];
}

class ReviewSubmitting extends ReviewState {
  const ReviewSubmitting();
}

class ReviewSubmitted extends ReviewState {
  final ReviewEntity review;

  const ReviewSubmitted(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewError extends ReviewState {
  final String message;

  const ReviewError(this.message);

  @override
  List<Object?> get props => [message];
}

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewsRepository repository;

  ReviewCubit({required this.repository}) : super(const ReviewInitial());

  Future<void> fetchUserReviews(int userId) async {
    emit(const ReviewLoading());
    try {
      final reviews = await repository.fetchUserReviews(userId);
      if (!isClosed) emit(ReviewsLoaded(reviews));
    } on NetworkException catch (e) {
      if (!isClosed) emit(ReviewError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(ReviewError(e.message));
    } catch (e) {
      if (!isClosed) emit(ReviewError(e.toString()));
    }
  }

  Future<void> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  }) async {
    emit(const ReviewSubmitting());
    try {
      final review = await repository.submitReview(
        dealId,
        rating: rating,
        comment: comment,
        tags: tags,
      );
      if (!isClosed) emit(ReviewSubmitted(review));
    } on NetworkException catch (e) {
      if (!isClosed) emit(ReviewError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(ReviewError(e.message));
    } catch (e) {
      if (!isClosed) emit(ReviewError(e.toString()));
    }
  }
}
