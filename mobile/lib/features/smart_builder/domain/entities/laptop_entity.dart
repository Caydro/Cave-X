import 'package:equatable/equatable.dart';

class LaptopConfigurationEntity extends Equatable {
  final int id;
  final int laptopId;
  final String? sku;
  final int cpuId;
  final String? cpuName;
  final int? gpuId;
  final String? gpuName;
  final int ramGb;
  final String? ramType;
  final int? ramSpeedMts;
  final bool? ramSoldered;
  final int storageGb;
  final String? storageKind;
  final int? gpuTgpW;
  final String? region;
  final int? pricePiastres;
  final int? msrpUsdCents;
  final double? mobileScore;

  const LaptopConfigurationEntity({
    required this.id,
    required this.laptopId,
    this.sku,
    required this.cpuId,
    this.cpuName,
    this.gpuId,
    this.gpuName,
    required this.ramGb,
    this.ramType,
    this.ramSpeedMts,
    this.ramSoldered,
    required this.storageGb,
    this.storageKind,
    this.gpuTgpW,
    this.region,
    this.pricePiastres,
    this.msrpUsdCents,
    this.mobileScore,
  });

  String get displayLabel {
    final parts = <String>[
      if (cpuName != null && cpuName!.isNotEmpty) cpuName!,
      if (gpuName != null && gpuName!.isNotEmpty) gpuName!,
      '${ramGb}GB RAM',
      '${storageGb}GB ${storageKind ?? 'SSD'}',
    ];
    return parts.join(' • ');
  }

  @override
  List<Object?> get props => [
        id,
        laptopId,
        sku,
        cpuId,
        cpuName,
        gpuId,
        gpuName,
        ramGb,
        ramType,
        ramSpeedMts,
        ramSoldered,
        storageGb,
        storageKind,
        gpuTgpW,
        region,
        pricePiastres,
        msrpUsdCents,
        mobileScore,
      ];
}

class LaptopStoreLinkEntity extends Equatable {
  final int productId;
  final String productSlug;
  final String productName;
  final int? pricePiastres;
  final int? salePricePiastres;
  final bool inStock;

  const LaptopStoreLinkEntity({
    required this.productId,
    required this.productSlug,
    required this.productName,
    this.pricePiastres,
    this.salePricePiastres,
    this.inStock = false,
  });

  @override
  List<Object?> get props => [
        productId,
        productSlug,
        productName,
        pricePiastres,
        salePricePiastres,
        inStock,
      ];
}

class LaptopModelEntity extends Equatable {
  final int id;
  final String displayName;
  final String slug;
  final String? manufacturerName;
  final int? manufacturerId;
  final String? series;
  final String? category;
  final double? screenSizeIn;
  final String? resolution;
  final int? refreshHz;
  final String? panelType;
  final int? srgbPct;
  final double? weightKg;
  final double? batteryWh;
  final int? chargerW;
  final bool? upgradeableRam;
  final bool? upgradeableStorage;
  final int? coolingTier;
  final int? releaseYear;
  final double? headlineScore;
  final List<LaptopConfigurationEntity> configurations;
  final List<LaptopStoreLinkEntity> storeLinks;
  final Map<String, double> mobileScores;

  const LaptopModelEntity({
    required this.id,
    required this.displayName,
    required this.slug,
    this.manufacturerName,
    this.manufacturerId,
    this.series,
    this.category,
    this.screenSizeIn,
    this.resolution,
    this.refreshHz,
    this.panelType,
    this.srgbPct,
    this.weightKg,
    this.batteryWh,
    this.chargerW,
    this.upgradeableRam,
    this.upgradeableStorage,
    this.coolingTier,
    this.releaseYear,
    this.headlineScore,
    this.configurations = const [],
    this.storeLinks = const [],
    this.mobileScores = const {},
  });

  @override
  List<Object?> get props => [
        id,
        displayName,
        slug,
        manufacturerName,
        manufacturerId,
        series,
        category,
        screenSizeIn,
        resolution,
        refreshHz,
        panelType,
        srgbPct,
        weightKg,
        batteryWh,
        chargerW,
        upgradeableRam,
        upgradeableStorage,
        coolingTier,
        releaseYear,
        headlineScore,
        configurations,
        storeLinks,
        mobileScores,
      ];
}

class PaginatedLaptopsEntity extends Equatable {
  final List<LaptopModelEntity> items;
  final String? nextCursor;
  final bool hasMore;
  final int limit;

  const PaginatedLaptopsEntity({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
    this.limit = 20,
  });

  @override
  List<Object?> get props => [items, nextCursor, hasMore, limit];
}
