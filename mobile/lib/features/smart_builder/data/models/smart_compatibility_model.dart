import '../../domain/entities/smart_compatibility_entity.dart';

int _toInt(dynamic v, {int fallback = 0}) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? fallback;
}

class SmartCompatibilityCheckItemModel extends SmartCompatibilityCheckItemEntity {
  const SmartCompatibilityCheckItemModel({
    required super.status,
    required super.code,
    required super.messageEn,
    required super.messageAr,
    super.involvedComponents,
  });

  factory SmartCompatibilityCheckItemModel.fromJson(Map<String, dynamic> json) {
    final rawInvolved = json['involved_components'];
    final involved = rawInvolved is List
        ? rawInvolved.map((e) => _toInt(e)).where((id) => id > 0).toList()
        : const <int>[];

    return SmartCompatibilityCheckItemModel(
      status: (json['status'] ?? 'unknown').toString(),
      code: (json['code'] ?? '').toString(),
      messageEn: (json['message_en'] ?? json['message'] ?? '').toString(),
      messageAr: (json['message_ar'] ?? json['message'] ?? '').toString(),
      involvedComponents: involved,
    );
  }
}

class SmartCompatibilitySummaryModel extends SmartCompatibilitySummaryEntity {
  const SmartCompatibilitySummaryModel({
    super.ok,
    super.warning,
    super.error,
    super.unknown,
  });

  factory SmartCompatibilitySummaryModel.fromJson(Map<String, dynamic> json) {
    return SmartCompatibilitySummaryModel(
      ok: _toInt(json['ok']),
      warning: _toInt(json['warning']),
      error: _toInt(json['error']),
      unknown: _toInt(json['unknown']),
    );
  }
}

class SmartCompatibilityModel extends SmartCompatibilityEntity {
  const SmartCompatibilityModel({
    super.overallStatus,
    super.isCompatible,
    super.estimatedWattage,
    super.recommendedPsuWattage,
    super.summary,
    super.checks,
  });

  factory SmartCompatibilityModel.fromJson(Map<String, dynamic> json) {
    final summaryRaw = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : const <String, dynamic>{};

    final checksRaw = json['checks'] is List
        ? json['checks'] as List<dynamic>
        : const <dynamic>[];

    return SmartCompatibilityModel(
      overallStatus: (json['overall_status'] ?? 'unknown').toString(),
      isCompatible: json['is_compatible'] == true,
      estimatedWattage: _toInt(json['estimated_wattage']),
      recommendedPsuWattage: _toInt(json['recommended_psu_wattage']),
      summary: SmartCompatibilitySummaryModel.fromJson(summaryRaw),
      checks: checksRaw
          .whereType<Map>()
          .map((e) =>
              SmartCompatibilityCheckItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
