import 'package:equatable/equatable.dart';
import 'smart_compatibility_entity.dart';

class ReportMetaEntity extends Equatable {
  final int? buildId;
  final String buildHash;
  final int scoringVersion;
  final int rulesetVersion;
  final String locale;
  final String? generatedAt;
  final bool cached;

  const ReportMetaEntity({
    this.buildId,
    required this.buildHash,
    this.scoringVersion = 1,
    this.rulesetVersion = 1,
    this.locale = 'en',
    this.generatedAt,
    this.cached = false,
  });

  @override
  List<Object?> get props => [
        buildId,
        buildHash,
        scoringVersion,
        rulesetVersion,
        locale,
        generatedAt,
        cached,
      ];
}

class ReportWorkloadBadgeEntity extends Equatable {
  final String workloadCode;
  final String name;
  final double score;
  final String verdict;

  const ReportWorkloadBadgeEntity({
    required this.workloadCode,
    required this.name,
    required this.score,
    required this.verdict,
  });

  @override
  List<Object?> get props => [workloadCode, name, score, verdict];
}

class ReportSummaryEntity extends Equatable {
  final double overallScore;
  final String verdict;
  final bool isCompatible;
  final String compatibilityStatus;
  final int bottleneckCount;
  final int criticalBottleneckCount;
  final int totalMsrpUsdCents;
  final List<ReportWorkloadBadgeEntity> bestWorkloads;
  final List<ReportWorkloadBadgeEntity> worstWorkloads;

  const ReportSummaryEntity({
    required this.overallScore,
    required this.verdict,
    required this.isCompatible,
    required this.compatibilityStatus,
    this.bottleneckCount = 0,
    this.criticalBottleneckCount = 0,
    this.totalMsrpUsdCents = 0,
    this.bestWorkloads = const [],
    this.worstWorkloads = const [],
  });

  @override
  List<Object?> get props => [
        overallScore,
        verdict,
        isCompatible,
        compatibilityStatus,
        bottleneckCount,
        criticalBottleneckCount,
        totalMsrpUsdCents,
        bestWorkloads,
        worstWorkloads,
      ];
}

class ReportComponentItemEntity extends Equatable {
  final int id;
  final String typeCode;
  final String displayName;
  final String slug;
  final String? manufacturer;
  final int? releaseYear;
  final int? msrpUsdCents;
  final double? headlineScore;
  final bool hasStoreLink;

  const ReportComponentItemEntity({
    required this.id,
    required this.typeCode,
    required this.displayName,
    required this.slug,
    this.manufacturer,
    this.releaseYear,
    this.msrpUsdCents,
    this.headlineScore,
    this.hasStoreLink = false,
  });

  @override
  List<Object?> get props => [
        id,
        typeCode,
        displayName,
        slug,
        manufacturer,
        releaseYear,
        msrpUsdCents,
        headlineScore,
        hasStoreLink,
      ];
}

class ReportPowerEntity extends Equatable {
  final int estimatedWattage;
  final int recommendedPsuWattage;
  final int? psuWattage;
  final int? headroomWatts;
  final double? headroomPct;
  final String status; // ok | tight | insufficient | unknown

  const ReportPowerEntity({
    this.estimatedWattage = 0,
    this.recommendedPsuWattage = 0,
    this.psuWattage,
    this.headroomWatts,
    this.headroomPct,
    this.status = 'unknown',
  });

  @override
  List<Object?> get props => [
        estimatedWattage,
        recommendedPsuWattage,
        psuWattage,
        headroomWatts,
        headroomPct,
        status,
      ];
}

class ReportWorkloadEntity extends Equatable {
  final String workloadCode;
  final String nameEn;
  final String nameAr;
  final String name;
  final bool isCoreMvp;
  final double score;
  final String verdict;
  final String verdictAr;
  final String confidence;
  final double dataCompletenessPct;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> blockers;

  const ReportWorkloadEntity({
    required this.workloadCode,
    required this.nameEn,
    required this.nameAr,
    required this.name,
    this.isCoreMvp = false,
    required this.score,
    required this.verdict,
    this.verdictAr = '',
    this.confidence = 'medium',
    this.dataCompletenessPct = 100.0,
    this.strengths = const [],
    this.weaknesses = const [],
    this.blockers = const [],
  });

  @override
  List<Object?> get props => [
        workloadCode,
        nameEn,
        nameAr,
        name,
        isCoreMvp,
        score,
        verdict,
        verdictAr,
        confidence,
        dataCompletenessPct,
        strengths,
        weaknesses,
        blockers,
      ];
}

class ReportBottleneckEntity extends Equatable {
  final String code;
  final String severity; // critical | warning | info
  final String? componentType;
  final String messageEn;
  final String messageAr;
  final String message;
  final String suggestedFixEn;
  final String suggestedFixAr;
  final String suggestedFix;

  const ReportBottleneckEntity({
    required this.code,
    required this.severity,
    this.componentType,
    this.messageEn = '',
    this.messageAr = '',
    required this.message,
    this.suggestedFixEn = '',
    this.suggestedFixAr = '',
    this.suggestedFix = '',
  });

  @override
  List<Object?> get props => [
        code,
        severity,
        componentType,
        messageEn,
        messageAr,
        message,
        suggestedFixEn,
        suggestedFixAr,
        suggestedFix,
      ];
}

class UpgradeStoreLinkEntity extends Equatable {
  final int storeProductId;
  final bool isPrimary;
  final String? productName;
  final int? basePricePiastres;
  final int? salePricePiastres;

  const UpgradeStoreLinkEntity({
    required this.storeProductId,
    this.isPrimary = false,
    this.productName,
    this.basePricePiastres,
    this.salePricePiastres,
  });

  @override
  List<Object?> get props => [
        storeProductId,
        isPrimary,
        productName,
        basePricePiastres,
        salePricePiastres,
      ];
}

class ReportUpgradeEntity extends Equatable {
  final String slot;
  final String? currentComponentName;
  final int recommendedComponentId;
  final String recommendedComponentName;
  final String recommendedComponentSlug;
  final String? recommendedManufacturer;
  final int? recommendedMsrpUsdCents;
  final double scoreBefore;
  final double scoreAfter;
  final double scoreGain;
  final bool hasStoreLink;
  final List<UpgradeStoreLinkEntity> storeLinks;
  final String reasonEn;
  final String reasonAr;
  final String reason;

  const ReportUpgradeEntity({
    required this.slot,
    this.currentComponentName,
    required this.recommendedComponentId,
    required this.recommendedComponentName,
    this.recommendedComponentSlug = '',
    this.recommendedManufacturer,
    this.recommendedMsrpUsdCents,
    required this.scoreBefore,
    required this.scoreAfter,
    required this.scoreGain,
    this.hasStoreLink = false,
    this.storeLinks = const [],
    this.reasonEn = '',
    this.reasonAr = '',
    required this.reason,
  });

  int? get primaryStoreProductId {
    if (storeLinks.isEmpty) return null;
    for (final link in storeLinks) {
      if (link.isPrimary) return link.storeProductId;
    }
    return storeLinks.first.storeProductId;
  }

  @override
  List<Object?> get props => [
        slot,
        currentComponentName,
        recommendedComponentId,
        recommendedComponentName,
        recommendedComponentSlug,
        recommendedManufacturer,
        recommendedMsrpUsdCents,
        scoreBefore,
        scoreAfter,
        scoreGain,
        hasStoreLink,
        storeLinks,
        reasonEn,
        reasonAr,
        reason,
      ];
}

class BuildReportEntity extends Equatable {
  final ReportMetaEntity meta;
  final ReportSummaryEntity summary;
  final List<ReportComponentItemEntity> components;
  final SmartCompatibilityEntity compatibility;
  final ReportPowerEntity power;
  final List<ReportWorkloadEntity> workloads;
  final List<ReportBottleneckEntity> bottlenecks;
  final List<ReportUpgradeEntity> upgrades;
  final List<String> disclaimers;
  final String? shareToken;
  final String? buildName;
  final String? buildKind;
  final Map<String, dynamic>? laptopExtras;

  const BuildReportEntity({
    required this.meta,
    required this.summary,
    this.components = const [],
    this.compatibility = const SmartCompatibilityEntity(),
    this.power = const ReportPowerEntity(),
    this.workloads = const [],
    this.bottlenecks = const [],
    this.upgrades = const [],
    this.disclaimers = const [],
    this.shareToken,
    this.buildName,
    this.buildKind,
    this.laptopExtras,
  });

  @override
  List<Object?> get props => [
        meta,
        summary,
        components,
        compatibility,
        power,
        workloads,
        bottlenecks,
        upgrades,
        disclaimers,
        shareToken,
        buildName,
        buildKind,
        laptopExtras,
      ];
}
