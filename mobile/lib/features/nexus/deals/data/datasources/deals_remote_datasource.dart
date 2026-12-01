import '../../../../../core/network/api_client.dart';
import '../../domain/entities/offer_entity.dart';
import '../models/deal_model.dart';
import '../models/offer_model.dart';

abstract class DealsRemoteDataSource {
  Future<OfferModel> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  });

  Future<OfferModel> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  });

  Future<AcceptOfferResult> acceptOffer(int offerId);

  Future<OfferModel> declineOffer(int offerId);

  Future<OfferModel> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  });

  Future<DealModel> getDeal(int dealId);

  Future<DealModel> cancelDeal(
    int dealId, {
    required String reason,
  });
}

class DealsRemoteDataSourceImpl implements DealsRemoteDataSource {
  final ApiClient apiClient;

  DealsRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic> _unwrapMap(Map<String, dynamic>? body) {
    if (body == null) return <String, dynamic>{};
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return body;
  }

  @override
  Future<OfferModel> sendOffer({
    required int conversationId,
    required double amount,
    String? message,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/conversations/$conversationId/offers',
      data: {
        'amount': amount,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
    final data = _unwrapMap(response.data);
    final offerJson =
        data['offer'] is Map<String, dynamic> ? data['offer'] as Map<String, dynamic> : data;
    return OfferModel.fromJson(offerJson);
  }

  @override
  Future<OfferModel> sendListingOffer({
    required int listingId,
    required double amount,
    String? message,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/listings/$listingId/offers',
      data: {
        'amount': amount,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
    final data = _unwrapMap(response.data);
    final offerJson =
        data['offer'] is Map<String, dynamic> ? data['offer'] as Map<String, dynamic> : data;
    return OfferModel.fromJson(offerJson);
  }

  @override
  Future<AcceptOfferResult> acceptOffer(int offerId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/offers/$offerId/accept',
    );
    final data = _unwrapMap(response.data);
    final dealJson = data['deal'] is Map<String, dynamic>
        ? data['deal'] as Map<String, dynamic>
        : data;
    final offerJson = data['offer'] is Map<String, dynamic>
        ? data['offer'] as Map<String, dynamic>
        : null;

    return AcceptOfferResult(
      deal: DealModel.fromJson(dealJson),
      offer: offerJson != null ? OfferModel.fromJson(offerJson) : null,
    );
  }

  @override
  Future<OfferModel> declineOffer(int offerId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/offers/$offerId/decline',
    );
    final data = _unwrapMap(response.data);
    final offerJson =
        data['offer'] is Map<String, dynamic> ? data['offer'] as Map<String, dynamic> : data;
    return OfferModel.fromJson(offerJson);
  }

  @override
  Future<OfferModel> counterOffer(
    int offerId, {
    required double amount,
    String? message,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/offers/$offerId/counter',
      data: {
        'amount': amount,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
    final data = _unwrapMap(response.data);
    final offerJson =
        data['offer'] is Map<String, dynamic> ? data['offer'] as Map<String, dynamic> : data;
    return OfferModel.fromJson(offerJson);
  }

  @override
  Future<DealModel> getDeal(int dealId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/deals/$dealId',
    );
    final data = _unwrapMap(response.data);
    final dealJson =
        data['deal'] is Map<String, dynamic> ? data['deal'] as Map<String, dynamic> : data;
    return DealModel.fromJson(dealJson);
  }

  @override
  Future<DealModel> cancelDeal(
    int dealId, {
    required String reason,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/cancel',
      data: {'reason': reason.trim()},
    );
    final data = _unwrapMap(response.data);
    final dealJson =
        data['deal'] is Map<String, dynamic> ? data['deal'] as Map<String, dynamic> : data;
    return DealModel.fromJson(dealJson);
  }
}
