import '../../domain/entities/compatibility_entity.dart';

class CompatibilityCheckModel extends CompatibilityCheckEntity {
  const CompatibilityCheckModel({
    required super.key,
    required super.status,
    required super.title,
    required super.description,
  });

  factory CompatibilityCheckModel.fromJson(Map<String, dynamic> json) {
    return CompatibilityCheckModel(
      key: json['key'] as String? ?? '',
      status: json['status'] as String? ?? 'info',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class CompatibilityResultModel extends CompatibilityResultEntity {
  const CompatibilityResultModel({
    required super.isCompatible,
    required super.totalPricePiastres,
    required super.totalTdpWatts,
    required super.recommendedPsuWatts,
    required super.psuLoadPercentage,
    required super.populatedSlotsCount,
    required super.checks,
  });

  factory CompatibilityResultModel.fromJson(Map<String, dynamic> json) {
    final checksList = (json['checks'] as List<dynamic>?)
            ?.map((e) => CompatibilityCheckModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return CompatibilityResultModel(
      isCompatible: json['is_compatible'] == true || json['is_compatible'] == 1,
      totalPricePiastres: json['total_price_piastres'] as int? ?? 0,
      totalTdpWatts: json['total_tdp_watts'] as int? ?? 0,
      recommendedPsuWatts: json['recommended_psu_watts'] as int? ?? 0,
      psuLoadPercentage: json['psu_load_percentage'] as int? ?? 0,
      populatedSlotsCount: json['populated_slots_count'] as int? ?? 0,
      checks: checksList,
    );
  }
}
