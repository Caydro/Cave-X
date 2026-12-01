import '../../domain/entities/software_compatibility_entity.dart';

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

bool _toBool(dynamic v, {bool fallback = false}) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return fallback;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

class SoftwareRequirementModel extends SoftwareRequirementEntity {
  const SoftwareRequirementModel({
    required super.tier,
    super.targetResolution,
    super.targetFps,
    super.minCpuSingle,
    super.minCpuMulti,
    super.minGpuScore,
    super.minVramGb,
    super.minRamGb,
    super.storageGb,
    super.needsSsd,
  });

  factory SoftwareRequirementModel.fromJson(Map<String, dynamic> json) {
    return SoftwareRequirementModel(
      tier: (json['tier'] ?? 'minimum').toString(),
      targetResolution: json['target_resolution']?.toString(),
      targetFps: _toIntOrNull(json['target_fps']),
      minCpuSingle: _toDoubleOrNull(json['min_cpu_single']),
      minCpuMulti: _toDoubleOrNull(json['min_cpu_multi']),
      minGpuScore: _toDoubleOrNull(json['min_gpu_score']),
      minVramGb: _toDoubleOrNull(json['min_vram_gb']),
      minRamGb: _toIntOrNull(json['min_ram_gb']),
      storageGb: _toIntOrNull(json['storage_gb']),
      needsSsd: _toBool(json['needs_ssd']),
    );
  }
}

class SoftwareTitleModel extends SoftwareTitleEntity {
  const SoftwareTitleModel({
    required super.id,
    required super.name,
    required super.kind,
    super.vendor,
    super.releaseYear,
    super.requirements,
  });

  factory SoftwareTitleModel.fromJson(Map<String, dynamic> json) {
    final reqsRaw =
        json['requirements'] is List ? json['requirements'] as List : const [];
    return SoftwareTitleModel(
      id: _toInt(json['id']),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      kind: (json['kind'] ?? 'other').toString(),
      vendor: json['vendor']?.toString(),
      releaseYear: _toIntOrNull(json['release_year']),
      requirements: reqsRaw
          .whereType<Map>()
          .map((e) => SoftwareRequirementModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class PaginatedSoftwareTitlesModel extends PaginatedSoftwareTitlesEntity {
  const PaginatedSoftwareTitlesModel({
    required super.items,
    super.nextCursor,
    super.hasMore,
    super.limit,
  });

  factory PaginatedSoftwareTitlesModel.fromJson(Map<String, dynamic> body) {
    final dataField = body['data'];
    Map<String, dynamic> container = body;
    List<dynamic> rawItems = const [];

    if (dataField is Map) {
      container = _asMap(dataField);
      rawItems = (container['items'] ?? container['data'] ?? const [])
          as List<dynamic>;
    } else if (dataField is List) {
      rawItems = dataField;
    } else if (body['items'] is List) {
      rawItems = body['items'] as List<dynamic>;
    }

    final meta = _asMap(container['meta'] ?? body['meta']);

    return PaginatedSoftwareTitlesModel(
      items: rawItems
          .whereType<Map>()
          .map((e) => SoftwareTitleModel.fromJson(_asMap(e)))
          .toList(),
      nextCursor: meta['next_cursor']?.toString(),
      hasMore: _toBool(meta['has_more']),
      limit: _toInt(meta['limit'], fallback: 20),
    );
  }
}

class SoftwareSpecDeltaModel extends SoftwareSpecDeltaEntity {
  const SoftwareSpecDeltaModel({
    required super.metric,
    required super.status,
    super.requiredValue,
    super.actualValue,
    required super.message,
  });

  factory SoftwareSpecDeltaModel.fromJson(Map<String, dynamic> json) {
    return SoftwareSpecDeltaModel(
      metric: (json['metric'] ?? json['component'] ?? '').toString(),
      status: (json['status'] ?? 'pass').toString(),
      requiredValue: json['required']?.toString() ??
          json['required_value']?.toString(),
      actualValue:
          json['actual']?.toString() ?? json['actual_value']?.toString(),
      message: (json['message'] ?? json['reason'] ?? '').toString(),
    );
  }
}

class SoftwareTierResultModel extends SoftwareTierResultEntity {
  const SoftwareTierResultModel({
    required super.tier,
    required super.status,
    super.targetResolution,
    super.targetFps,
    super.summary,
    super.deltas,
  });

  factory SoftwareTierResultModel.fromJson(Map<String, dynamic> json) {
    final deltasRaw = json['deltas'] is List
        ? json['deltas'] as List
        : (json['spec_deltas'] is List
            ? json['spec_deltas'] as List
            : const []);
    return SoftwareTierResultModel(
      tier: (json['tier'] ?? 'minimum').toString(),
      status: (json['status'] ?? json['verdict'] ?? 'pass').toString(),
      targetResolution: json['target_resolution']?.toString(),
      targetFps: _toIntOrNull(json['target_fps']),
      summary: json['summary']?.toString(),
      deltas: deltasRaw
          .whereType<Map>()
          .map((e) => SoftwareSpecDeltaModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class SoftwareCheckEntryModel extends SoftwareCheckEntryEntity {
  const SoftwareCheckEntryModel({
    required super.software,
    required super.overallStatus,
    super.tierResults,
  });

  factory SoftwareCheckEntryModel.fromJson(Map<String, dynamic> json) {
    final softwareMap = _asMap(json['software'] ?? json['title']);
    final resolvedSoftware = softwareMap.isNotEmpty
        ? SoftwareTitleModel.fromJson(softwareMap)
        : SoftwareTitleModel(
            id: _toInt(json['software_id']),
            name: (json['software_name'] ?? json['name'] ?? 'Software')
                .toString(),
            kind: (json['kind'] ?? 'other').toString(),
          );
    final tiersRaw = json['tier_results'] is List
        ? json['tier_results'] as List
        : (json['tiers'] is List ? json['tiers'] as List : const []);

    return SoftwareCheckEntryModel(
      software: resolvedSoftware,
      overallStatus:
          (json['overall_status'] ?? json['status'] ?? 'pass').toString(),
      tierResults: tiersRaw
          .whereType<Map>()
          .map((e) => SoftwareTierResultModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class CanIRunResultModel extends CanIRunResultEntity {
  const CanIRunResultModel({super.results});

  factory CanIRunResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _asMap(json['data']) : json;
    final rawResults = data['results'] is List
        ? data['results'] as List
        : (data['software_checks'] is List
            ? data['software_checks'] as List
            : (json['data'] is List ? json['data'] as List : const []));

    if (rawResults.isEmpty && data['tier_results'] is List) {
      return CanIRunResultModel(
        results: [SoftwareCheckEntryModel.fromJson(data)],
      );
    }

    return CanIRunResultModel(
      results: rawResults
          .whereType<Map>()
          .map((e) => SoftwareCheckEntryModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}
