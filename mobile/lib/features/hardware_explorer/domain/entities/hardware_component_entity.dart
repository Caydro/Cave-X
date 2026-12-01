import 'package:equatable/equatable.dart';

class HardwareHeadlineScoreEntity extends Equatable {
  final String metricKey;
  final double score;
  final String confidence;

  const HardwareHeadlineScoreEntity({
    required this.metricKey,
    required this.score,
    required this.confidence,
  });

  @override
  List<Object?> get props => [metricKey, score, confidence];
}

class HardwareListSummaryEntity extends Equatable {
  final Map<String, dynamic> specs;
  final HardwareHeadlineScoreEntity? headlineScore;

  const HardwareListSummaryEntity({
    this.specs = const {},
    this.headlineScore,
  });

  @override
  List<Object?> get props => [specs, headlineScore];
}

class HardwareScoreEntity extends Equatable {
  final String metricKey;
  final double? rawValue;
  final double normalizedScore;
  final String confidence;
  final int scoringVersion;

  const HardwareScoreEntity({
    required this.metricKey,
    this.rawValue,
    required this.normalizedScore,
    required this.confidence,
    this.scoringVersion = 1,
  });

  @override
  List<Object?> get props => [
        metricKey,
        rawValue,
        normalizedScore,
        confidence,
        scoringVersion,
      ];
}

class HardwareStoreLinkEntity extends Equatable {
  final int productId;
  final String productSlug;
  final String productName;
  final int? pricePiastres;
  final int? salePricePiastres;
  final bool inStock;
  final int stockQuantity;
  final bool isPrimary;

  const HardwareStoreLinkEntity({
    required this.productId,
    required this.productSlug,
    required this.productName,
    this.pricePiastres,
    this.salePricePiastres,
    this.inStock = false,
    this.stockQuantity = 0,
    this.isPrimary = true,
  });

  int? get effectivePricePiastres => salePricePiastres ?? pricePiastres;

  double? get effectivePriceInEgp =>
      effectivePricePiastres != null ? effectivePricePiastres! / 100.0 : null;

  @override
  List<Object?> get props => [
        productId,
        productSlug,
        productName,
        pricePiastres,
        salePricePiastres,
        inStock,
        stockQuantity,
        isPrimary,
      ];
}

class HardwareRelatedRefEntity extends Equatable {
  final int id;
  final String typeCode;
  final String slug;
  final String displayName;
  final int? releaseYear;

  const HardwareRelatedRefEntity({
    required this.id,
    required this.typeCode,
    required this.slug,
    required this.displayName,
    this.releaseYear,
  });

  @override
  List<Object?> get props => [id, typeCode, slug, displayName, releaseYear];
}

class HardwareComponentEntity extends Equatable {
  final int id;
  final String typeCode;
  final int? manufacturerId;
  final String? manufacturerName;
  final String? family;
  final String? model;
  final String displayName;
  final String slug;
  final String? codename;
  final String? architecture;
  final String? segment;
  final int? releaseYear;
  final String? releaseDate;
  final int? msrpUsdCents;
  final String? imagePath;
  final int completenessScore;
  final String? dataStatus;
  final HardwareListSummaryEntity listSummary;
  final Map<String, dynamic> specs;
  final List<HardwareScoreEntity> scores;
  final HardwareStoreLinkEntity? storeLink;
  final HardwareRelatedRefEntity? predecessor;
  final HardwareRelatedRefEntity? successor;

  const HardwareComponentEntity({
    required this.id,
    required this.typeCode,
    this.manufacturerId,
    this.manufacturerName,
    this.family,
    this.model,
    required this.displayName,
    required this.slug,
    this.codename,
    this.architecture,
    this.segment,
    this.releaseYear,
    this.releaseDate,
    this.msrpUsdCents,
    this.imagePath,
    this.completenessScore = 0,
    this.dataStatus,
    this.listSummary = const HardwareListSummaryEntity(),
    this.specs = const {},
    this.scores = const [],
    this.storeLink,
    this.predecessor,
    this.successor,
  });

  double? get msrpUsd =>
      msrpUsdCents != null ? msrpUsdCents! / 100.0 : null;

  @override
  List<Object?> get props => [
        id,
        typeCode,
        manufacturerId,
        manufacturerName,
        family,
        model,
        displayName,
        slug,
        codename,
        architecture,
        segment,
        releaseYear,
        releaseDate,
        msrpUsdCents,
        imagePath,
        completenessScore,
        dataStatus,
        listSummary,
        specs,
        scores,
        storeLink,
        predecessor,
        successor,
      ];
}

class PaginatedHardwareComponentsEntity extends Equatable {
  final List<HardwareComponentEntity> items;
  final String? nextCursor;
  final String? prevCursor;
  final bool hasMore;
  final int limit;

  const PaginatedHardwareComponentsEntity({
    this.items = const [],
    this.nextCursor,
    this.prevCursor,
    this.hasMore = false,
    this.limit = 20,
  });

  @override
  List<Object?> get props => [items, nextCursor, prevCursor, hasMore, limit];
}
