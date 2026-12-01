import '../../domain/entities/offer_entity.dart';

class OfferModel extends OfferEntity {
  const OfferModel({
    required super.id,
    required super.listingId,
    super.conversationId,
    required super.buyerId,
    super.sellerId,
    super.parentOfferId,
    required super.amount,
    required super.status,
    super.message,
    required super.createdAt,
    super.updatedAt,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      listingId: (json['listing_id'] as num?)?.toInt() ?? 0,
      conversationId: (json['conversation_id'] as num?)?.toInt(),
      buyerId: (json['buyer_id'] as num?)?.toInt() ?? 0,
      sellerId: (json['seller_id'] as num?)?.toInt(),
      parentOfferId: (json['parent_offer_id'] as num?)?.toInt(),
      amount: _parseDouble(json['amount']),
      status: OfferStatus.fromString(_extractEnumValue(json['status'])),
      message: json['message']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
    );
  }

  static String? _extractEnumValue(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return raw;
    if (raw is Map && raw['value'] != null) return raw['value'].toString();
    return raw.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
