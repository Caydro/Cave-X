import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/deal_entity.dart';
import '../../domain/entities/offer_entity.dart';
import '../../domain/repositories/deals_repository.dart';

abstract class OfferState extends Equatable {
  const OfferState();

  @override
  List<Object?> get props => [];
}

class OfferInitial extends OfferState {
  const OfferInitial();
}

class OfferSubmitting extends OfferState {
  final int? activeOfferId;

  const OfferSubmitting({this.activeOfferId});

  @override
  List<Object?> get props => [activeOfferId];
}

class OfferSuccess extends OfferState {
  final OfferEntity offer;
  final String? notice;

  const OfferSuccess({required this.offer, this.notice});

  @override
  List<Object?> get props => [offer, notice];
}

class OfferAccepted extends OfferState {
  final DealEntity deal;
  final OfferEntity? offer;

  const OfferAccepted({required this.deal, this.offer});

  @override
  List<Object?> get props => [deal, offer];
}

class OfferConflict extends OfferState {
  final String message;

  const OfferConflict(this.message);

  @override
  List<Object?> get props => [message];
}

class OfferError extends OfferState {
  final String message;

  const OfferError(this.message);

  @override
  List<Object?> get props => [message];
}

class OfferCubit extends Cubit<OfferState> {
  final DealsRepository repository;

  OfferCubit({required this.repository}) : super(const OfferInitial());

  Future<void> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  }) async {
    emit(const OfferSubmitting());
    try {
      final offer = await repository.sendOffer(
        conversationId: conversationId,
        amount: amount,
        message: message,
      );
      emit(OfferSuccess(offer: offer, notice: 'Offer sent'));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  }) async {
    emit(const OfferSubmitting());
    try {
      final offer = await repository.sendListingOffer(
        listingId: listingId,
        amount: amount,
        message: message,
      );
      emit(OfferSuccess(offer: offer, notice: 'Offer sent'));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> acceptOffer(int offerId) async {
    emit(OfferSubmitting(activeOfferId: offerId));
    try {
      final result = await repository.acceptOffer(offerId);
      emit(OfferAccepted(deal: result.deal, offer: result.offer));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> declineOffer(int offerId) async {
    emit(OfferSubmitting(activeOfferId: offerId));
    try {
      final offer = await repository.declineOffer(offerId);
      emit(OfferSuccess(offer: offer, notice: 'Offer declined'));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  }) async {
    emit(OfferSubmitting(activeOfferId: offerId));
    try {
      final offer = await repository.counterOffer(
        offerId,
        amount: amount,
        message: message,
      );
      emit(OfferSuccess(offer: offer, notice: 'Counter offer sent'));
    } catch (e) {
      _handleError(e);
    }
  }

  void reset() => emit(const OfferInitial());

  void _handleError(Object error) {
    if (error is ServerException) {
      if (error.statusCode == 409) {
        emit(OfferConflict(
          error.message.isNotEmpty
              ? error.message
              : 'This listing is no longer available or already reserved.',
        ));
        return;
      }
      emit(OfferError(error.message));
      return;
    }
    if (error is NetworkException) {
      emit(OfferError(error.message));
      return;
    }
    emit(OfferError(error.toString()));
  }
}
