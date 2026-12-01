import '../../domain/entities/deal_entity.dart';
import '../../domain/entities/offer_entity.dart';
import '../../domain/repositories/deals_repository.dart';
import '../datasources/deals_remote_datasource.dart';

class DealsRepositoryImpl implements DealsRepository {
  final DealsRemoteDataSource remoteDataSource;

  DealsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<OfferEntity> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  }) {
    return remoteDataSource.sendOffer(
      conversationId: conversationId,
      amount: amount,
      message: message,
    );
  }

  @override
  Future<OfferEntity> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  }) {
    return remoteDataSource.sendListingOffer(
      listingId: listingId,
      amount: amount,
      message: message,
    );
  }

  @override
  Future<AcceptOfferResult> acceptOffer(int offerId) {
    return remoteDataSource.acceptOffer(offerId);
  }

  @override
  Future<OfferEntity> declineOffer(int offerId) {
    return remoteDataSource.declineOffer(offerId);
  }

  @override
  Future<OfferEntity> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  }) {
    return remoteDataSource.counterOffer(
      offerId,
      amount: amount,
      message: message,
    );
  }

  @override
  Future<DealEntity> getDeal(int dealId) {
    return remoteDataSource.getDeal(dealId);
  }

  @override
  Future<DealEntity> cancelDeal(
    int dealId, {
    required String reason,
  }) {
    return remoteDataSource.cancelDeal(dealId, reason: reason);
  }
}
