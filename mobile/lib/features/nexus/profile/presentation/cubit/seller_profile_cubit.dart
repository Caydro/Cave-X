import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../../reviews/domain/repositories/reviews_repository.dart';
import '../../domain/entities/seller_profile_entity.dart';
import '../../domain/repositories/seller_profile_repository.dart';

abstract class SellerProfileState extends Equatable {
  const SellerProfileState();

  @override
  List<Object?> get props => [];
}

class SellerProfileInitial extends SellerProfileState {
  const SellerProfileInitial();
}

class SellerProfileLoading extends SellerProfileState {
  const SellerProfileLoading();
}

class SellerProfileLoaded extends SellerProfileState {
  final SellerProfileEntity profile;
  final bool isActionLoading;
  final String? notice;

  const SellerProfileLoaded(
    this.profile, {
    this.isActionLoading = false,
    this.notice,
  });

  @override
  List<Object?> get props => [profile, isActionLoading, notice];
}

class SellerProfileError extends SellerProfileState {
  final String message;

  const SellerProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

class SellerProfileCubit extends Cubit<SellerProfileState> {
  final SellerProfileRepository repository;
  final ReviewsRepository reviewsRepository;

  SellerProfileCubit({
    required this.repository,
    required this.reviewsRepository,
  }) : super(const SellerProfileInitial());

  Future<void> fetchProfile(int userId) async {
    emit(const SellerProfileLoading());
    try {
      var profile = await repository.fetchSellerProfile(userId);
      if (profile.reviews.isEmpty && profile.reviewsCount > 0) {
        try {
          final reviews = await reviewsRepository.fetchUserReviews(userId);
          profile = profile.copyWith(reviews: reviews);
        } catch (_) {
          // Non-fatal: keep profile without reviews if secondary call fails.
        }
      }
      if (!isClosed) emit(SellerProfileLoaded(profile));
    } on NetworkException catch (e) {
      if (!isClosed) emit(SellerProfileError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(SellerProfileError(e.message));
    } catch (e) {
      if (!isClosed) emit(SellerProfileError(e.toString()));
    }
  }

  Future<void> toggleBlock() async {
    final current = state;
    if (current is! SellerProfileLoaded) return;

    emit(SellerProfileLoaded(current.profile, isActionLoading: true));
    try {
      final wasBlocked = current.profile.isBlocked;
      if (wasBlocked) {
        await repository.unblockUser(current.profile.id);
      } else {
        await repository.blockUser(current.profile.id);
      }
      if (!isClosed) {
        emit(
          SellerProfileLoaded(
            current.profile.copyWith(isBlocked: !wasBlocked),
            notice: wasBlocked ? 'User unblocked.' : 'User blocked.',
          ),
        );
      }
    } on NetworkException catch (e) {
      if (!isClosed) emit(SellerProfileLoaded(current.profile, notice: e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(SellerProfileLoaded(current.profile, notice: e.message));
    } catch (e) {
      if (!isClosed) {
        emit(SellerProfileLoaded(current.profile, notice: e.toString()));
      }
    }
  }
}
