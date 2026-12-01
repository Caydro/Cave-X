import '../entities/deal_entity.dart';
import '../entities/offer_entity.dart';

abstract class DealsRepository {
  Future<OfferEntity> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  });

  Future<OfferEntity> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  });

  Future<AcceptOfferResult> acceptOffer(int offerId);

  Future<OfferEntity> declineOffer(int offerId);

  Future<OfferEntity> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  });

  Future<DealEntity> getDeal(int dealId);

  Future<DealEntity> cancelDeal(
    int dealId, {
    required String reason,
  });
}
