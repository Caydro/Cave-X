import 'package:flutter_test/flutter_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/nexus/deals/data/models/deal_model.dart';
import 'package:cave_x/features/nexus/deals/data/models/offer_model.dart';
import 'package:cave_x/features/nexus/deals/domain/entities/deal_entity.dart';
import 'package:cave_x/features/nexus/deals/domain/entities/offer_entity.dart';
import 'package:cave_x/features/nexus/deals/domain/repositories/deals_repository.dart';
import 'package:cave_x/features/nexus/deals/presentation/cubit/deal_cubit.dart';
import 'package:cave_x/features/nexus/deals/presentation/cubit/offer_cubit.dart';

class _FakeDealsRepository implements DealsRepository {
  bool shouldThrow409OnAccept = false;
  bool shouldThrowServerError = false;

  final _now = DateTime(2026, 12, 1, 12, 0);

  OfferEntity _sampleOffer({
    int id = 10,
    double amount = 9500,
    OfferStatus status = OfferStatus.pending,
    int? parentOfferId,
  }) {
    return OfferEntity(
      id: id,
      listingId: 1,
      conversationId: 5,
      buyerId: 2,
      sellerId: 3,
      parentOfferId: parentOfferId,
      amount: amount,
      status: status,
      createdAt: _now,
    );
  }

  DealEntity _sampleDeal({
    int id = 20,
    DealStatus status = DealStatus.offerAccepted,
    String? cancelReason,
  }) {
    return DealEntity(
      id: id,
      listingId: 1,
      buyerId: 2,
      sellerId: 3,
      offerId: 10,
      agreedPrice: 9500,
      status: status,
      cancelReason: cancelReason,
      createdAt: _now,
    );
  }

  @override
  Future<OfferEntity> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  }) async {
    if (shouldThrowServerError) {
      throw const ServerException(message: 'Failed to send offer', statusCode: 422);
    }
    return _sampleOffer(amount: amount);
  }

  @override
  Future<OfferEntity> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  }) async {
    return _sampleOffer(amount: amount);
  }

  @override
  Future<AcceptOfferResult> acceptOffer(int offerId) async {
    if (shouldThrow409OnAccept) {
      throw const ServerException(
        message: 'Listing is already reserved.',
        statusCode: 409,
      );
    }
    return AcceptOfferResult(
      offer: _sampleOffer(id: offerId, status: OfferStatus.accepted),
      deal: _sampleDeal(),
    );
  }

  @override
  Future<OfferEntity> declineOffer(int offerId) async {
    return _sampleOffer(id: offerId, status: OfferStatus.declined);
  }

  @override
  Future<OfferEntity> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  }) async {
    return _sampleOffer(
      id: offerId + 1,
      amount: amount,
      parentOfferId: offerId,
    );
  }

  @override
  Future<DealEntity> getDeal(int dealId) async {
    return _sampleDeal(id: dealId);
  }

  @override
  Future<DealEntity> cancelDeal(int dealId, {required String reason}) async {
    return _sampleDeal(
      id: dealId,
      status: DealStatus.cancelled,
      cancelReason: reason,
    );
  }
}

void main() {
  late _FakeDealsRepository repo;
  late OfferCubit offerCubit;
  late DealCubit dealCubit;

  setUp(() {
    repo = _FakeDealsRepository();
    offerCubit = OfferCubit(repository: repo);
    dealCubit = DealCubit(repository: repo);
  });

  tearDown(() async {
    await offerCubit.close();
    await dealCubit.close();
  });

  group('Models', () {
    test('DealModel.fromJson parses deal fields and status', () {
      final model = DealModel.fromJson({
        'id': 42,
        'listing_id': 7,
        'buyer_id': 2,
        'seller_id': 3,
        'offer_id': 15,
        'agreed_price': '11400.00',
        'status': 'offer_accepted',
        'created_at': '2026-12-01T10:00:00Z',
      });

      expect(model.id, 42);
      expect(model.listingId, 7);
      expect(model.agreedPrice, 11400.0);
      expect(model.status, DealStatus.offerAccepted);
      expect(model.canCancel, isTrue);
    });

    test('OfferModel.fromJson parses offer fields and status', () {
      final model = OfferModel.fromJson({
        'id': 15,
        'listing_id': 7,
        'conversation_id': 9,
        'buyer_id': 2,
        'amount': 9500,
        'status': 'pending',
        'created_at': '2026-12-01T10:00:00Z',
      });

      expect(model.id, 15);
      expect(model.amount, 9500.0);
      expect(model.status, OfferStatus.pending);
      expect(model.isPending, isTrue);
    });
  });

  group('OfferCubit', () {
    test('sendOffer emits OfferSubmitting then OfferSuccess', () async {
      await offerCubit.sendOffer(conversationId: 5, amount: 9500);
      expect(offerCubit.state, isA<OfferSuccess>());
      final state = offerCubit.state as OfferSuccess;
      expect(state.offer.amount, 9500);
    });

    test('acceptOffer emits OfferAccepted on success', () async {
      await offerCubit.acceptOffer(10);
      expect(offerCubit.state, isA<OfferAccepted>());
      final state = offerCubit.state as OfferAccepted;
      expect(state.deal.status, DealStatus.offerAccepted);
    });

    test('acceptOffer emits OfferConflict on 409 ServerException', () async {
      repo.shouldThrow409OnAccept = true;
      await offerCubit.acceptOffer(10);
      expect(offerCubit.state, isA<OfferConflict>());
      final state = offerCubit.state as OfferConflict;
      expect(state.message, contains('reserved'));
    });

    test('declineOffer and counterOffer emit OfferSuccess', () async {
      await offerCubit.declineOffer(10);
      expect((offerCubit.state as OfferSuccess).offer.status, OfferStatus.declined);

      await offerCubit.counterOffer(10, amount: 10200);
      final counterState = offerCubit.state as OfferSuccess;
      expect(counterState.offer.amount, 10200);
      expect(counterState.offer.parentOfferId, 10);
    });
  });

  group('DealCubit', () {
    test('fetchDeal emits DealLoaded', () async {
      await dealCubit.fetchDeal(20);
      expect(dealCubit.state, isA<DealLoaded>());
      expect((dealCubit.state as DealLoaded).deal.id, 20);
    });

    test('cancelDeal emits DealCancelled with reason', () async {
      await dealCubit.fetchDeal(20);
      await dealCubit.cancelDeal(20, reason: 'Changed mind');
      expect(dealCubit.state, isA<DealCancelled>());
      final state = dealCubit.state as DealCancelled;
      expect(state.deal.status, DealStatus.cancelled);
      expect(state.deal.cancelReason, 'Changed mind');
    });
  });
}
