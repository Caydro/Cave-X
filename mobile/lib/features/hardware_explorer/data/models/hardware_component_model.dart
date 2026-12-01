import '../../domain/entities/hardware_component_entity.dart';
import '../../domain/entities/hardware_facets_entity.dart';
import '../../domain/entities/hardware_type_entity.dart';

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _toDouble(dynamic v) {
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

class HardwareTypeModel extends HardwareTypeEntity {
  const HardwareTypeModel({
    required super.id,
    required super.code,
    required super.name,
    required super.slug,
    required super.count,
  });

  factory HardwareTypeModel.fromJson(Map<String, dynamic> json) {
    final code = (json['code'] ?? json['slug'] ?? '').toString();
    return HardwareTypeModel(
      id: _toInt(json['id']) ?? 0,
      code: code,
      name: (json['name'] ?? code.toUpperCase()).toString(),
      slug: (json['slug'] ?? code).toString(),
      count: _toInt(json['count'] ?? json['components_count']) ?? 0,
    );
  }
}

class HardwareHeadlineScoreModel extends HardwareHeadlineScoreEntity {
  const HardwareHeadlineScoreModel({
    required super.metricKey,
    required super.score,
    required super.confidence,
  });

  factory HardwareHeadlineScoreModel.fromJson(Map<String, dynamic> json) {
    return HardwareHeadlineScoreModel(
      metricKey: (json['metric_key'] ?? 'overall').toString(),
      score: _toDouble(json['score'] ?? json['normalized_score']) ?? 0.0,
      confidence: (json['confidence'] ?? 'medium').toString(),
    );
  }
}

class HardwareListSummaryModel extends HardwareListSummaryEntity {
  const HardwareListSummaryModel({
    super.specs,
    super.headlineScore,
  });

  factory HardwareListSummaryModel.fromJson(Map<String, dynamic> json) {
    final specs = _asMap(json['specs']);
    final rawHeadline = json['headline_score'];
    return HardwareListSummaryModel(
      specs: specs,
      headlineScore: rawHeadline is Map
          ? HardwareHeadlineScoreModel.fromJson(_asMap(rawHeadline))
          : null,
    );
  }
}

class HardwareScoreModel extends HardwareScoreEntity {
  const HardwareScoreModel({
    required super.metricKey,
    super.rawValue,
    required super.normalizedScore,
    required super.confidence,
    super.scoringVersion,
  });

  factory HardwareScoreModel.fromJson(Map<String, dynamic> json) {
    return HardwareScoreModel(
      metricKey: (json['metric_key'] ?? '').toString(),
      rawValue: _toDouble(json['raw_value']),
      normalizedScore: _toDouble(json['normalized_score'] ?? json['score']) ?? 0.0,
      confidence: (json['confidence'] ?? 'medium').toString(),
      scoringVersion: _toInt(json['scoring_version']) ?? 1,
    );
  }
}

class HardwareStoreLinkModel extends HardwareStoreLinkEntity {
  const HardwareStoreLinkModel({
    required super.productId,
    required super.productSlug,
    required super.productName,
    super.pricePiastres,
    super.salePricePiastres,
    super.inStock,
    super.stockQuantity,
    super.isPrimary,
  });

  factory HardwareStoreLinkModel.fromJson(Map<String, dynamic> json) {
    final product = _asMap(json['store_product'] ?? json['product']);
    final src = product.isNotEmpty ? product : json;

    final stockQty = _toInt(
          src['stock_quantity'] ?? src['stock'] ?? json['stock_quantity'],
        ) ??
        0;
    final explicitInStock = json['in_stock'] ?? src['in_stock'];

    return HardwareStoreLinkModel(
      productId: _toInt(json['store_product_id'] ?? src['id'] ?? json['product_id']) ?? 0,
      productSlug: (src['slug'] ?? json['product_slug'] ?? '').toString(),
      productName: (src['name'] ?? src['name_en'] ?? json['product_name'] ?? '').toString(),
      pricePiastres: _toInt(src['base_price_piastres'] ?? src['price_piastres'] ?? json['price_piastres']),
      salePricePiastres: _toInt(src['sale_price_piastres'] ?? json['sale_price_piastres']),
      inStock: explicitInStock != null ? _toBool(explicitInStock) : stockQty > 0,
      stockQuantity: stockQty,
      isPrimary: _toBool(json['is_primary'], fallback: true),
    );
  }
}

class HardwareRelatedRefModel extends HardwareRelatedRefEntity {
  const HardwareRelatedRefModel({
    required super.id,
    required super.typeCode,
    required super.slug,
    required super.displayName,
    super.releaseYear,
  });

  factory HardwareRelatedRefModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackTypeCode = '',
  }) {
    final typeMap = _asMap(json['type']);
    return HardwareRelatedRefModel(
      id: _toInt(json['id']) ?? 0,
      typeCode: (json['type_code'] ?? typeMap['code'] ?? fallbackTypeCode).toString(),
      slug: (json['slug'] ?? '').toString(),
      displayName: (json['display_name'] ?? json['name'] ?? json['model'] ?? '').toString(),
      releaseYear: _toInt(json['release_year']),
    );
  }
}

class HardwareComponentModel extends HardwareComponentEntity {
  const HardwareComponentModel({
    required super.id,
    required super.typeCode,
    super.manufacturerId,
    super.manufacturerName,
    super.family,
    super.model,
    required super.displayName,
    required super.slug,
    super.codename,
    super.architecture,
    super.segment,
    super.releaseYear,
    super.releaseDate,
    super.msrpUsdCents,
    super.imagePath,
    super.completenessScore,
    super.dataStatus,
    super.listSummary,
    super.specs,
    super.scores,
    super.storeLink,
    super.predecessor,
    super.successor,
  });

  factory HardwareComponentModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackTypeCode,
  }) {
    final typeMap = _asMap(json['type']);
    final typeCode = (json['type_code'] ?? typeMap['code'] ?? fallbackTypeCode ?? '').toString();

    final manufacturerMap = _asMap(json['manufacturer']);
    final manufacturerName = json['manufacturer_name']?.toString() ??
        (manufacturerMap['name']?.toString());

    final rawSummary = _asMap(json['list_summary'] ?? json['list_summary_json']);
    final listSummary = HardwareListSummaryModel.fromJson(rawSummary);

    final rawSpecs = _asMap(json['specs'] ?? json['typed_spec'] ?? json['specs_json']);

    final rawScores = json['scores'];
    final scores = rawScores is List
        ? rawScores
            .whereType<Map>()
            .map((e) => HardwareScoreModel.fromJson(_asMap(e)))
            .toList()
        : <HardwareScoreEntity>[];

    HardwareStoreLinkEntity? storeLink;
    final rawStoreLink = json['store_link'] ?? json['store_product_link'];
    if (rawStoreLink is Map) {
      storeLink = HardwareStoreLinkModel.fromJson(_asMap(rawStoreLink));
    } else if (json['store_links'] is List && (json['store_links'] as List).isNotEmpty) {
      final first = (json['store_links'] as List).first;
      if (first is Map) {
        storeLink = HardwareStoreLinkModel.fromJson(_asMap(first));
      }
    }

    final rawPred = json['predecessor'];
    final predecessor = rawPred is Map
        ? HardwareRelatedRefModel.fromJson(_asMap(rawPred), fallbackTypeCode: typeCode)
        : null;

    final rawSucc = json['successor'];
    final successor = rawSucc is Map
        ? HardwareRelatedRefModel.fromJson(_asMap(rawSucc), fallbackTypeCode: typeCode)
        : null;

    return HardwareComponentModel(
      id: _toInt(json['id']) ?? 0,
      typeCode: typeCode,
      manufacturerId: _toInt(json['manufacturer_id'] ?? manufacturerMap['id']),
      manufacturerName: manufacturerName,
      family: json['family']?.toString(),
      model: json['model']?.toString(),
      displayName: (json['display_name'] ?? json['name'] ?? json['model'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      codename: json['codename']?.toString(),
      architecture: json['architecture']?.toString(),
      segment: json['segment']?.toString(),
      releaseYear: _toInt(json['release_year']),
      releaseDate: json['release_date']?.toString(),
      msrpUsdCents: _toInt(json['msrp_usd_cents']),
      imagePath: json['image_path']?.toString(),
      completenessScore: _toInt(json['completeness_score']) ?? 0,
      dataStatus: json['data_status']?.toString(),
      listSummary: listSummary,
      specs: rawSpecs.isNotEmpty ? rawSpecs : listSummary.specs,
      scores: scores,
      storeLink: storeLink,
      predecessor: predecessor,
      successor: successor,
    );
  }
}

class PaginatedHardwareComponentsModel extends PaginatedHardwareComponentsEntity {
  const PaginatedHardwareComponentsModel({
    super.items,
    super.nextCursor,
    super.prevCursor,
    super.hasMore,
    super.limit,
  });

  factory PaginatedHardwareComponentsModel.fromJson(
    Map<String, dynamic> body, {
    String? fallbackTypeCode,
  }) {
    final dataField = body['data'];
    Map<String, dynamic> container = body;
    List<dynamic> rawItems = const [];

    if (dataField is Map) {
      container = _asMap(dataField);
      rawItems = (container['items'] ?? container['data'] ?? const []) as List<dynamic>;
    } else if (dataField is List) {
      rawItems = dataField;
    } else if (body['items'] is List) {
      rawItems = body['items'] as List<dynamic>;
    }

    final meta = _asMap(container['meta'] ?? body['meta']);

    final items = rawItems
        .whereType<Map>()
        .map((e) => HardwareComponentModel.fromJson(
              _asMap(e),
              fallbackTypeCode: fallbackTypeCode,
            ))
        .toList();

    return PaginatedHardwareComponentsModel(
      items: items,
      nextCursor: meta['next_cursor']?.toString(),
      prevCursor: meta['prev_cursor']?.toString(),
      hasMore: _toBool(meta['has_more']),
      limit: _toInt(meta['limit']) ?? 20,
    );
  }
}

class HardwareFacetsModel extends HardwareFacetsEntity {
  const HardwareFacetsModel({
    super.years,
    super.manufacturers,
    super.segments,
    super.specFacets,
  });

  factory HardwareFacetsModel.fromJson(Map<String, dynamic> body) {
    final data = body['data'] is Map ? _asMap(body['data']) : body;

    final rawYears = (data['years'] ?? data['release_years'] ?? const []) as List<dynamic>;
    final years = rawYears.map(_toInt).whereType<int>().toList()..sort((a, b) => b.compareTo(a));

    final rawManufacturers = (data['manufacturers'] ?? const []) as List<dynamic>;
    final manufacturers = rawManufacturers.whereType<Map>().map((m) {
      final map = _asMap(m);
      return HardwareManufacturerFacetEntity(
        id: _toInt(map['id']) ?? 0,
        name: (map['name'] ?? '').toString(),
        slug: map['slug']?.toString(),
        count: _toInt(map['count'] ?? map['components_count']) ?? 0,
      );
    }).toList();

    final rawSegments = (data['segments'] ?? const []) as List<dynamic>;
    final segments = rawSegments.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();

    final rawSpecs = _asMap(data['specs'] ?? data['spec_facets']);
    final specFacets = <String, List<dynamic>>{};
    rawSpecs.forEach((key, value) {
      if (value is List) {
        specFacets[key] = List<dynamic>.from(value);
      }
    });

    return HardwareFacetsModel(
      years: years,
      manufacturers: manufacturers,
      segments: segments,
      specFacets: specFacets,
    );
  }
}
