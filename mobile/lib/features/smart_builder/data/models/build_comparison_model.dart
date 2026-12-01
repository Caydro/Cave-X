import '../../domain/entities/build_comparison_entity.dart';
import 'build_report_model.dart';

double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0.0;
}

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

class WorkloadDeltaModel extends WorkloadDeltaEntity {
  const WorkloadDeltaModel({
    required super.workloadCode,
    required super.name,
    required super.scoreA,
    required super.scoreB,
    required super.delta,
    required super.verdictA,
    required super.verdictB,
  });

  factory WorkloadDeltaModel.fromJson(Map<String, dynamic> json) {
    return WorkloadDeltaModel(
      workloadCode: (json['workload_code'] ?? '').toString(),
      name: (json['name'] ?? json['workload_code'] ?? '').toString(),
      scoreA: _toDouble(json['score_a']),
      scoreB: _toDouble(json['score_b']),
      delta: _toDouble(json['delta']),
      verdictA: (json['verdict_a'] ?? '').toString(),
      verdictB: (json['verdict_b'] ?? '').toString(),
    );
  }
}

class ComparisonDeltasModel extends ComparisonDeltasEntity {
  const ComparisonDeltasModel({
    required super.overallScoreDelta,
    required super.estimatedWattageDelta,
    required super.totalMsrpUsdCentsDelta,
    required super.winner,
    super.workloads,
  });

  factory ComparisonDeltasModel.fromJson(Map<String, dynamic> json) {
    final rawWorkloads =
        json['workloads'] is List ? json['workloads'] as List : const [];
    return ComparisonDeltasModel(
      overallScoreDelta: _toDouble(json['overall_score_delta']),
      estimatedWattageDelta: _toInt(json['estimated_wattage_delta']),
      totalMsrpUsdCentsDelta: _toInt(json['total_msrp_usd_cents_delta']),
      winner: (json['winner'] ?? 'tie').toString(),
      workloads: rawWorkloads
          .whereType<Map>()
          .map((e) => WorkloadDeltaModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class BuildComparisonModel extends BuildComparisonEntity {
  const BuildComparisonModel({
    required super.buildA,
    required super.buildB,
    required super.deltas,
  });

  factory BuildComparisonModel.fromJson(Map<String, dynamic> json) {
    return BuildComparisonModel(
      buildA: BuildReportModel.fromJson(_asMap(json['build_a'])),
      buildB: BuildReportModel.fromJson(_asMap(json['build_b'])),
      deltas: ComparisonDeltasModel.fromJson(_asMap(json['deltas'])),
    );
  }
}
