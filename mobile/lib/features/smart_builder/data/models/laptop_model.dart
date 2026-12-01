import '../../domain/entities/laptop_entity.dart';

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

bool? _toBoolOrNull(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return null;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

class LaptopConfigurationModel extends LaptopConfigurationEntity {
  const LaptopConfigurationModel({
    required super.id,
    required super.laptopId,
    super.sku,
    required super.cpuId,
    super.cpuName,
    super.gpuId,
    super.gpuName,
    required super.ramGb,
    super.ramType,
    super.ramSpeedMts,
    super.ramSoldered,
    required super.storageGb,
    super.storageKind,
    super.gpuTgpW,
    super.region,
    super.pricePiastres,
    super.msrpUsdCents,
    super.mobileScore,
  });

  factory LaptopConfigurationModel.fromJson(Map<String, dynamic> json) {
    final cpu = _asMap(json['cpu']);
    final gpu = _asMap(json['gpu']);

    return LaptopConfigurationModel(
      id: _toInt(json['id']),
      laptopId: _toInt(json['laptop_id']),
      sku: json['sku']?.toString(),
      cpuId: _toInt(json['cpu_id'] ?? cpu['id']),
      cpuName: (json['cpu_name'] ?? cpu['display_name'] ?? cpu['name'])
          ?.toString(),
      gpuId: _toIntOrNull(json['gpu_id'] ?? gpu['id']),
      gpuName: (json['gpu_name'] ?? gpu['display_name'] ?? gpu['name'])
          ?.toString(),
      ramGb: _toInt(json['ram_gb']),
      ramType: json['ram_type']?.toString(),
      ramSpeedMts: _toIntOrNull(json['ram_speed_mts']),
      ramSoldered: _toBoolOrNull(json['ram_soldered']),
      storageGb: _toInt(json['storage_gb']),
      storageKind: json['storage_kind']?.toString(),
      gpuTgpW: _toIntOrNull(json['gpu_tgp_w']),
      region: json['region']?.toString(),
      pricePiastres: _toIntOrNull(json['price_piastres']),
      msrpUsdCents: _toIntOrNull(json['msrp_usd_cents']),
      mobileScore: _toDoubleOrNull(json['mobile_score'] ?? json['score']),
    );
  }
}

class LaptopStoreLinkModel extends LaptopStoreLinkEntity {
  const LaptopStoreLinkModel({
    required super.productId,
    required super.productSlug,
    required super.productName,
    super.pricePiastres,
    super.salePricePiastres,
    super.inStock,
  });

  factory LaptopStoreLinkModel.fromJson(Map<String, dynamic> json) {
    final product = _asMap(json['product']);
    return LaptopStoreLinkModel(
      productId: _toInt(json['product_id'] ?? product['id'] ?? json['id']),
      productSlug:
          (json['product_slug'] ?? product['slug'] ?? json['slug'] ?? '')
              .toString(),
      productName:
          (json['product_name'] ?? product['name'] ?? json['name'] ?? '')
              .toString(),
      pricePiastres:
          _toIntOrNull(json['price_piastres'] ?? product['price_piastres']),
      salePricePiastres: _toIntOrNull(
          json['sale_price_piastres'] ?? product['sale_price_piastres']),
      inStock: _toBoolOrNull(json['in_stock'] ?? product['in_stock']) ?? false,
    );
  }
}

class LaptopModelModel extends LaptopModelEntity {
  const LaptopModelModel({
    required super.id,
    required super.displayName,
    required super.slug,
    super.manufacturerName,
    super.manufacturerId,
    super.series,
    super.category,
    super.screenSizeIn,
    super.resolution,
    super.refreshHz,
    super.panelType,
    super.srgbPct,
    super.weightKg,
    super.batteryWh,
    super.chargerW,
    super.upgradeableRam,
    super.upgradeableStorage,
    super.coolingTier,
    super.releaseYear,
    super.headlineScore,
    super.configurations,
    super.storeLinks,
    super.mobileScores,
  });

  factory LaptopModelModel.fromJson(Map<String, dynamic> json) {
    final component = _asMap(json['component']);
    final laptopDetails = _asMap(json['laptop_model'] ?? json['specs']);
    final manufacturer = _asMap(json['manufacturer'] ?? component['manufacturer']);
    final listSummary = _asMap(json['list_summary_json'] ?? json['list_summary']);
    final summarySpecs = _asMap(listSummary['specs']);
    final headlineMap = _asMap(listSummary['headline_score']);

    final rawConfigs = json['configurations'] is List
        ? json['configurations'] as List
        : (json['laptop_configurations'] is List
            ? json['laptop_configurations'] as List
            : const []);

    final rawStoreLinks = json['store_links'] is List
        ? json['store_links'] as List
        : const [];

    final rawScores = json['mobile_scores'] ?? json['scores'];
    final mobileScores = <String, double>{};
    if (rawScores is Map) {
      rawScores.forEach((k, v) {
        final d = _toDoubleOrNull(v);
        if (d != null) mobileScores[k.toString()] = d;
      });
    } else if (rawScores is List) {
      for (final item in rawScores) {
        if (item is Map) {
          final key = (item['metric_key'] ?? item['key'] ?? '').toString();
          final val = _toDoubleOrNull(
              item['normalized_score'] ?? item['score'] ?? item['value']);
          if (key.isNotEmpty && val != null) {
            mobileScores[key] = val;
          }
        }
      }
    }

    T? pick<T>(String key, T? Function(dynamic) parser) {
      return parser(json[key] ??
          laptopDetails[key] ??
          component[key] ??
          summarySpecs[key]);
    }

    return LaptopModelModel(
      id: _toInt(json['id'] ?? json['component_id'] ?? component['id']),
      displayName: (json['display_name'] ??
              component['display_name'] ??
              json['name'] ??
              '')
          .toString(),
      slug: (json['slug'] ?? component['slug'] ?? '').toString(),
      manufacturerName: (json['manufacturer_name'] ??
              manufacturer['name'] ??
              component['manufacturer_name'])
          ?.toString(),
      manufacturerId: _toIntOrNull(json['manufacturer_id'] ??
          manufacturer['id'] ??
          component['manufacturer_id']),
      series: pick('series', (v) => v?.toString()),
      category: pick('category', (v) => v?.toString()),
      screenSizeIn: pick('screen_size_in', _toDoubleOrNull),
      resolution: pick('resolution', (v) => v?.toString()),
      refreshHz: pick('refresh_hz', _toIntOrNull),
      panelType: pick('panel_type', (v) => v?.toString()),
      srgbPct: pick('srgb_pct', _toIntOrNull),
      weightKg: pick('weight_kg', _toDoubleOrNull),
      batteryWh: pick('battery_wh', _toDoubleOrNull),
      chargerW: pick('charger_w', _toIntOrNull),
      upgradeableRam: pick('upgradeable_ram', _toBoolOrNull),
      upgradeableStorage: pick('upgradeable_storage', _toBoolOrNull),
      coolingTier: pick('cooling_tier', _toIntOrNull),
      releaseYear: pick('release_year', _toIntOrNull),
      headlineScore: _toDoubleOrNull(
        json['headline_score'] ??
            headlineMap['score'] ??
            headlineMap['normalized_score'],
      ),
      configurations: rawConfigs
          .whereType<Map>()
          .map((e) => LaptopConfigurationModel.fromJson(_asMap(e)))
          .toList(),
      storeLinks: rawStoreLinks
          .whereType<Map>()
          .map((e) => LaptopStoreLinkModel.fromJson(_asMap(e)))
          .toList(),
      mobileScores: mobileScores,
    );
  }
}

class PaginatedLaptopsModel extends PaginatedLaptopsEntity {
  const PaginatedLaptopsModel({
    required super.items,
    super.nextCursor,
    super.hasMore,
    super.limit,
  });

  factory PaginatedLaptopsModel.fromJson(Map<String, dynamic> body) {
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

    return PaginatedLaptopsModel(
      items: rawItems
          .whereType<Map>()
          .map((e) => LaptopModelModel.fromJson(_asMap(e)))
          .toList(),
      nextCursor: meta['next_cursor']?.toString(),
      hasMore: _toBoolOrNull(meta['has_more']) ?? false,
      limit: _toInt(meta['limit'], fallback: 20),
    );
  }
}
