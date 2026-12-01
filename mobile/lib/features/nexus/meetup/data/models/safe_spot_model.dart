import '../../domain/entities/safe_spot_entity.dart';

class SafeSpotModel extends SafeSpotEntity {
  const SafeSpotModel({
    required super.id,
    required super.name,
    required super.address,
    required super.lat,
    required super.lng,
    required super.type,
    super.openingHours,
    super.isActive,
  });

  factory SafeSpotModel.fromJson(Map<String, dynamic> json) {
    final rawHours = json['opening_hours'];
    return SafeSpotModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      lat: _parseDouble(json['lat'] ?? json['latitude']),
      lng: _parseDouble(json['lng'] ?? json['longitude']),
      type: json['type'] as String? ?? 'public',
      openingHours: rawHours is Map<String, dynamic> ? rawHours : null,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
