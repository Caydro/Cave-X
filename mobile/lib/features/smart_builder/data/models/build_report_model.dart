import '../../domain/entities/build_report_entity.dart';
import 'smart_compatibility_model.dart';

int? _toIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

int _toInt(dynamic v, {int fallback = 0}) => _toIntOrNull(v) ?? fallback;

double? _toDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

double _toDouble(dynamic v, {double fallback = 0.0}) =>
    _toDoubleOrNull(v) ?? fallback;

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

List<String> _asStringList(dynamic v) {
  if (v is List) {
    return v.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
  }
  return const [];
}

class ReportMetaModel extends ReportMetaEntity {
  const ReportMetaModel({
    super.buildId,
    required super.buildHash,
    super.scoringVersion,
    super.rulesetVersion,
    super.locale,
    super.generatedAt,
    super.cached,
  });

  factory ReportMetaModel.fromJson(Map<String, dynamic> json) {
    return ReportMetaModel(
      buildId: _toIntOrNull(json['build_id']),
      buildHash: (json['build_hash'] ?? '').toString(),
      scoringVersion: _toInt(json['scoring_version'], fallback: 1),
      rulesetVersion: _toInt(json['ruleset_version'], fallback: 1),
      locale: (json['locale'] ?? 'en').toString(),
      generatedAt: json['generated_at']?.toString(),
      cached: json['cached'] == true,
    );
  }
}

class ReportWorkloadBadgeModel extends ReportWorkloadBadgeEntity {
  const ReportWorkloadBadgeModel({
    required super.workloadCode,
    required super.name,
    required super.score,
    required super.verdict,
  });

  factory ReportWorkloadBadgeModel.fromJson(Map<String, dynamic> json) {
    return ReportWorkloadBadgeModel(
      workloadCode: (json['workload_code'] ?? '').toString(),
      name: (json['name'] ?? json['workload_code'] ?? '').toString(),
      score: _toDouble(json['score']),
      verdict: (json['verdict'] ?? '').toString(),
    );
  }
}

class ReportSummaryModel extends ReportSummaryEntity {
  const ReportSummaryModel({
    required super.overallScore,
    required super.verdict,
    required super.isCompatible,
    required super.compatibilityStatus,
    super.bottleneckCount,
    super.criticalBottleneckCount,
    super.totalMsrpUsdCents,
    super.bestWorkloads,
    super.worstWorkloads,
  });

  factory ReportSummaryModel.fromJson(Map<String, dynamic> json) {
    final bestRaw =
        json['best_workloads'] is List ? json['best_workloads'] as List : const [];
    final worstRaw =
        json['worst_workloads'] is List ? json['worst_workloads'] as List : const [];

    return ReportSummaryModel(
      overallScore: _toDouble(json['overall_score']),
      verdict: (json['verdict'] ?? 'Acceptable').toString(),
      isCompatible: json['is_compatible'] == true,
      compatibilityStatus: (json['compatibility_status'] ?? 'unknown').toString(),
      bottleneckCount: _toInt(json['bottleneck_count']),
      criticalBottleneckCount: _toInt(json['critical_bottleneck_count']),
      totalMsrpUsdCents: _toInt(json['total_msrp_usd_cents']),
      bestWorkloads: bestRaw
          .whereType<Map>()
          .map((e) => ReportWorkloadBadgeModel.fromJson(_asMap(e)))
          .toList(),
      worstWorkloads: worstRaw
          .whereType<Map>()
          .map((e) => ReportWorkloadBadgeModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class ReportComponentItemModel extends ReportComponentItemEntity {
  const ReportComponentItemModel({
    required super.id,
    required super.typeCode,
    required super.displayName,
    required super.slug,
    super.manufacturer,
    super.releaseYear,
    super.msrpUsdCents,
    super.headlineScore,
    super.hasStoreLink,
  });

  factory ReportComponentItemModel.fromJson(Map<String, dynamic> json) {
    return ReportComponentItemModel(
      id: _toInt(json['id']),
      typeCode: (json['type_code'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      manufacturer: json['manufacturer']?.toString(),
      releaseYear: _toIntOrNull(json['release_year']),
      msrpUsdCents: _toIntOrNull(json['msrp_usd_cents']),
      headlineScore: _toDoubleOrNull(json['headline_score']),
      hasStoreLink: json['has_store_link'] == true,
    );
  }
}

class ReportPowerModel extends ReportPowerEntity {
  const ReportPowerModel({
    super.estimatedWattage,
    super.recommendedPsuWattage,
    super.psuWattage,
    super.headroomWatts,
    super.headroomPct,
    super.status,
  });

  factory ReportPowerModel.fromJson(Map<String, dynamic> json) {
    return ReportPowerModel(
      estimatedWattage: _toInt(json['estimated_wattage']),
      recommendedPsuWattage: _toInt(json['recommended_psu_wattage']),
      psuWattage: _toIntOrNull(json['psu_wattage']),
      headroomWatts: _toIntOrNull(json['headroom_watts']),
      headroomPct: _toDoubleOrNull(json['headroom_pct']),
      status: (json['status'] ?? 'unknown').toString(),
    );
  }
}

class ReportWorkloadModel extends ReportWorkloadEntity {
  const ReportWorkloadModel({
    required super.workloadCode,
    required super.nameEn,
    required super.nameAr,
    required super.name,
    super.isCoreMvp,
    required super.score,
    required super.verdict,
    super.verdictAr,
    super.confidence,
    super.dataCompletenessPct,
    super.strengths,
    super.weaknesses,
    super.blockers,
  });

  factory ReportWorkloadModel.fromJson(Map<String, dynamic> json) {
    return ReportWorkloadModel(
      workloadCode: (json['workload_code'] ?? '').toString(),
      nameEn: (json['name_en'] ?? json['name'] ?? '').toString(),
      nameAr: (json['name_ar'] ?? json['name'] ?? '').toString(),
      name: (json['name'] ?? json['name_en'] ?? '').toString(),
      isCoreMvp: json['is_core_mvp'] == true,
      score: _toDouble(json['score']),
      verdict: (json['verdict'] ?? '').toString(),
      verdictAr: (json['verdict_ar'] ?? '').toString(),
      confidence: (json['confidence'] ?? 'medium').toString(),
      dataCompletenessPct: _toDouble(json['data_completeness_pct'], fallback: 100.0),
      strengths: _asStringList(json['strengths']),
      weaknesses: _asStringList(json['weaknesses']),
      blockers: _asStringList(json['blockers']),
    );
  }
}

class ReportBottleneckModel extends ReportBottleneckEntity {
  const ReportBottleneckModel({
    required super.code,
    required super.severity,
    super.componentType,
    super.messageEn,
    super.messageAr,
    required super.message,
    super.suggestedFixEn,
    super.suggestedFixAr,
    super.suggestedFix,
  });

  factory ReportBottleneckModel.fromJson(Map<String, dynamic> json) {
    return ReportBottleneckModel(
      code: (json['code'] ?? '').toString(),
      severity: (json['severity'] ?? 'warning').toString(),
      componentType: json['component_type']?.toString(),
      messageEn: (json['message_en'] ?? json['message'] ?? '').toString(),
      messageAr: (json['message_ar'] ?? json['message'] ?? '').toString(),
      message: (json['message'] ?? json['message_en'] ?? '').toString(),
      suggestedFixEn: (json['suggested_fix_en'] ?? json['suggested_fix'] ?? '').toString(),
      suggestedFixAr: (json['suggested_fix_ar'] ?? json['suggested_fix'] ?? '').toString(),
      suggestedFix: (json['suggested_fix'] ?? json['suggested_fix_en'] ?? '').toString(),
    );
  }
}

class UpgradeStoreLinkModel extends UpgradeStoreLinkEntity {
  const UpgradeStoreLinkModel({
    required super.storeProductId,
    super.isPrimary,
    super.productName,
    super.basePricePiastres,
    super.salePricePiastres,
  });

  factory UpgradeStoreLinkModel.fromJson(Map<String, dynamic> json) {
    final product = _asMap(json['product']);
    return UpgradeStoreLinkModel(
      storeProductId: _toInt(json['store_product_id']),
      isPrimary: json['is_primary'] == true,
      productName: product['name']?.toString() ?? product['name_en']?.toString(),
      basePricePiastres: _toIntOrNull(product['base_price_piastres']),
      salePricePiastres: _toIntOrNull(product['sale_price_piastres']),
    );
  }
}

class ReportUpgradeModel extends ReportUpgradeEntity {
  const ReportUpgradeModel({
    required super.slot,
    super.currentComponentName,
    required super.recommendedComponentId,
    required super.recommendedComponentName,
    super.recommendedComponentSlug,
    super.recommendedManufacturer,
    super.recommendedMsrpUsdCents,
    required super.scoreBefore,
    required super.scoreAfter,
    required super.scoreGain,
    super.hasStoreLink,
    super.storeLinks,
    super.reasonEn,
    super.reasonAr,
    required super.reason,
  });

  factory ReportUpgradeModel.fromJson(Map<String, dynamic> json) {
    final current = _asMap(json['current_component']);
    final recommended = _asMap(json['recommended_component']);
    final linksRaw =
        json['store_links'] is List ? json['store_links'] as List : const [];

    return ReportUpgradeModel(
      slot: (json['slot'] ?? '').toString(),
      currentComponentName: current['display_name']?.toString(),
      recommendedComponentId: _toInt(recommended['id']),
      recommendedComponentName:
          (recommended['display_name'] ?? '').toString(),
      recommendedComponentSlug: (recommended['slug'] ?? '').toString(),
      recommendedManufacturer: recommended['manufacturer']?.toString(),
      recommendedMsrpUsdCents: _toIntOrNull(recommended['msrp_usd_cents']),
      scoreBefore: _toDouble(json['score_before']),
      scoreAfter: _toDouble(json['score_after']),
      scoreGain: _toDouble(json['score_gain']),
      hasStoreLink: json['has_store_link'] == true,
      storeLinks: linksRaw
          .whereType<Map>()
          .map((e) => UpgradeStoreLinkModel.fromJson(_asMap(e)))
          .toList(),
      reasonEn: (json['reason_en'] ?? json['reason'] ?? '').toString(),
      reasonAr: (json['reason_ar'] ?? json['reason'] ?? '').toString(),
      reason: (json['reason'] ?? json['reason_en'] ?? '').toString(),
    );
  }
}

class BuildReportModel extends BuildReportEntity {
  const BuildReportModel({
    required super.meta,
    required super.summary,
    super.components,
    super.compatibility,
    super.power,
    super.workloads,
    super.bottlenecks,
    super.upgrades,
    super.disclaimers,
    super.shareToken,
    super.buildName,
    super.buildKind,
    super.laptopExtras,
  });

  factory BuildReportModel.fromJson(Map<String, dynamic> json) {
    final buildInfo = _asMap(json['build']);
    final laptopExtrasRaw = _asMap(json['laptop_extras']);
    final componentsRaw =
        json['components'] is List ? json['components'] as List : const [];
    final workloadsRaw =
        json['workloads'] is List ? json['workloads'] as List : const [];
    final bottlenecksRaw =
        json['bottlenecks'] is List ? json['bottlenecks'] as List : const [];
    final upgradesRaw =
        json['upgrades'] is List ? json['upgrades'] as List : const [];

    return BuildReportModel(
      meta: ReportMetaModel.fromJson(_asMap(json['meta'])),
      summary: ReportSummaryModel.fromJson(_asMap(json['summary'])),
      components: componentsRaw
          .whereType<Map>()
          .map((e) => ReportComponentItemModel.fromJson(_asMap(e)))
          .toList(),
      compatibility: SmartCompatibilityModel.fromJson(_asMap(json['compatibility'])),
      power: ReportPowerModel.fromJson(_asMap(json['power'])),
      workloads: workloadsRaw
          .whereType<Map>()
          .map((e) => ReportWorkloadModel.fromJson(_asMap(e)))
          .toList(),
      bottlenecks: bottlenecksRaw
          .whereType<Map>()
          .map((e) => ReportBottleneckModel.fromJson(_asMap(e)))
          .toList(),
      upgrades: upgradesRaw
          .whereType<Map>()
          .map((e) => ReportUpgradeModel.fromJson(_asMap(e)))
          .toList(),
      disclaimers: _asStringList(json['disclaimers']),
      shareToken: buildInfo['share_token']?.toString(),
      buildName: buildInfo['name']?.toString(),
      buildKind: buildInfo['kind']?.toString(),
      laptopExtras: laptopExtrasRaw.isNotEmpty ? laptopExtrasRaw : null,
    );
  }
}
