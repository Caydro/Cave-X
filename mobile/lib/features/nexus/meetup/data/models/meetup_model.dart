import '../../domain/entities/meetup_entity.dart';

class MeetupModel extends MeetupEntity {
  const MeetupModel({
    required super.id,
    required super.dealId,
    required super.proposedBy,
    required super.placeName,
    required super.address,
    required super.lat,
    required super.lng,
    required super.scheduledAt,
    super.note,
    required super.status,
    super.safeSpotId,
    super.buyerArrivedAt,
    super.sellerArrivedAt,
    super.createdAt,
  });

  factory MeetupModel.fromJson(Map<String, dynamic> json) {
    return MeetupModel(
      id: (json['id'] as num?)?.toInt() ??
          (json['meetup_id'] as num?)?.toInt() ??
          0,
      dealId: (json['deal_id'] as num?)?.toInt() ?? 0,
      proposedBy: (json['proposed_by'] as num?)?.toInt() ?? 0,
      placeName: json['place_name'] as String? ??
          json['place'] as String? ??
          'Meetup Spot',
      address: json['address'] as String? ?? '',
      lat: _parseDouble(json['lat'] ?? json['latitude']),
      lng: _parseDouble(json['lng'] ?? json['longitude']),
      scheduledAt:
          DateTime.tryParse(json['scheduled_at']?.toString() ?? '') ??
              DateTime.now(),
      note: json['note']?.toString(),
      status: MeetupStatus.fromString(_extractEnumValue(json['status'])),
      safeSpotId: (json['safe_spot_id'] as num?)?.toInt(),
      buyerArrivedAt:
          DateTime.tryParse(json['buyer_arrived_at']?.toString() ?? ''),
      sellerArrivedAt:
          DateTime.tryParse(json['seller_arrived_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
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

class HandshakeCodeModel extends HandshakeCodeEntity {
  const HandshakeCodeModel({
    required super.code,
    super.expiresAt,
  });

  factory HandshakeCodeModel.fromJson(Map<String, dynamic> json) {
    return HandshakeCodeModel(
      code: (json['code'] ?? json['handshake_code'] ?? '').toString(),
      expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? ''),
    );
  }
}
