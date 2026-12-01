import '../../domain/entities/deal_entity.dart';

class DealModel extends DealEntity {
  const DealModel({
    required super.id,
    required super.listingId,
    required super.buyerId,
    required super.sellerId,
    super.offerId,
    required super.agreedPrice,
    required super.status,
    super.completedAt,
    super.cancelledBy,
    super.cancelReason,
    required super.createdAt,
    super.updatedAt,
  });

  factory DealModel.fromJson(Map<String, dynamic> json) {
    return DealModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      listingId: (json['listing_id'] as num?)?.toInt() ??
          (json['listing'] is Map<String, dynamic>
              ? (json['listing']['id'] as num?)?.toInt() ?? 0
              : 0),
      buyerId: (json['buyer_id'] as num?)?.toInt() ??
          (json['buyer'] is Map<String, dynamic>
              ? (json['buyer']['id'] as num?)?.toInt() ?? 0
              : 0),
      sellerId: (json['seller_id'] as num?)?.toInt() ??
          (json['seller'] is Map<String, dynamic>
              ? (json['seller']['id'] as num?)?.toInt() ?? 0
              : 0),
      offerId: (json['offer_id'] as num?)?.toInt(),
      agreedPrice: _parseDouble(json['agreed_price'] ?? json['price']),
      status: DealStatus.fromString(_extractEnumValue(json['status'])),
      completedAt: DateTime.tryParse(json['completed_at']?.toString() ?? ''),
      cancelledBy: (json['cancelled_by'] as num?)?.toInt(),
      cancelReason: json['cancel_reason']?.toString(),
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
