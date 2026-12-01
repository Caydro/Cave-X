import 'package:equatable/equatable.dart';

class SoftwareRequirementEntity extends Equatable {
  final String tier; // minimum | recommended | high | ultra
  final String? targetResolution;
  final int? targetFps;
  final double? minCpuSingle;
  final double? minCpuMulti;
  final double? minGpuScore;
  final double? minVramGb;
  final int? minRamGb;
  final int? storageGb;
  final bool needsSsd;

  const SoftwareRequirementEntity({
    required this.tier,
    this.targetResolution,
    this.targetFps,
    this.minCpuSingle,
    this.minCpuMulti,
    this.minGpuScore,
    this.minVramGb,
    this.minRamGb,
    this.storageGb,
    this.needsSsd = false,
  });

  @override
  List<Object?> get props => [
        tier,
        targetResolution,
        targetFps,
        minCpuSingle,
        minCpuMulti,
        minGpuScore,
        minVramGb,
        minRamGb,
        storageGb,
        needsSsd,
      ];
}

class SoftwareTitleEntity extends Equatable {
  final int id;
  final String name;
  final String kind; // game | creative | dev | office | cad | ai | other
  final String? vendor;
  final int? releaseYear;
  final List<SoftwareRequirementEntity> requirements;

  const SoftwareTitleEntity({
    required this.id,
    required this.name,
    required this.kind,
    this.vendor,
    this.releaseYear,
    this.requirements = const [],
  });

  @override
  List<Object?> get props => [id, name, kind, vendor, releaseYear, requirements];
}

class PaginatedSoftwareTitlesEntity extends Equatable {
  final List<SoftwareTitleEntity> items;
  final String? nextCursor;
  final bool hasMore;
  final int limit;

  const PaginatedSoftwareTitlesEntity({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
    this.limit = 20,
  });

  @override
  List<Object?> get props => [items, nextCursor, hasMore, limit];
}

class SoftwareSpecDeltaEntity extends Equatable {
  final String metric; // cpu | gpu | vram | ram | storage | ssd
  final String status; // pass | marginal | fail
  final String? requiredValue;
  final String? actualValue;
  final String message;

  const SoftwareSpecDeltaEntity({
    required this.metric,
    required this.status,
    this.requiredValue,
    this.actualValue,
    required this.message,
  });

  @override
  List<Object?> get props => [
        metric,
        status,
        requiredValue,
        actualValue,
        message,
      ];
}

class SoftwareTierResultEntity extends Equatable {
  final String tier; // minimum | recommended | high | ultra
  final String status; // pass | marginal | fail
  final String? targetResolution;
  final int? targetFps;
  final String? summary;
  final List<SoftwareSpecDeltaEntity> deltas;

  const SoftwareTierResultEntity({
    required this.tier,
    required this.status,
    this.targetResolution,
    this.targetFps,
    this.summary,
    this.deltas = const [],
  });

  @override
  List<Object?> get props => [
        tier,
        status,
        targetResolution,
        targetFps,
        summary,
        deltas,
      ];
}

class SoftwareCheckEntryEntity extends Equatable {
  final SoftwareTitleEntity software;
  final String overallStatus; // pass | marginal | fail
  final List<SoftwareTierResultEntity> tierResults;

  const SoftwareCheckEntryEntity({
    required this.software,
    required this.overallStatus,
    this.tierResults = const [],
  });

  @override
  List<Object?> get props => [software, overallStatus, tierResults];
}

class CanIRunResultEntity extends Equatable {
  final List<SoftwareCheckEntryEntity> results;

  const CanIRunResultEntity({this.results = const []});

  @override
  List<Object?> get props => [results];
}
