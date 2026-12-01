import 'package:equatable/equatable.dart';

class SmartCompatibilityCheckItemEntity extends Equatable {
  final String status; // ok | warning | error | unknown
  final String code;
  final String messageEn;
  final String messageAr;
  final List<int> involvedComponents;

  const SmartCompatibilityCheckItemEntity({
    required this.status,
    required this.code,
    required this.messageEn,
    required this.messageAr,
    this.involvedComponents = const [],
  });

  String localizedMessage(String locale) =>
      locale == 'ar' && messageAr.isNotEmpty ? messageAr : messageEn;

  @override
  List<Object?> get props => [
        status,
        code,
        messageEn,
        messageAr,
        involvedComponents,
      ];
}

class SmartCompatibilitySummaryEntity extends Equatable {
  final int ok;
  final int warning;
  final int error;
  final int unknown;

  const SmartCompatibilitySummaryEntity({
    this.ok = 0,
    this.warning = 0,
    this.error = 0,
    this.unknown = 0,
  });

  @override
  List<Object?> get props => [ok, warning, error, unknown];
}

class SmartCompatibilityEntity extends Equatable {
  final String overallStatus; // ok | warning | error | unknown
  final bool isCompatible;
  final int estimatedWattage;
  final int recommendedPsuWattage;
  final SmartCompatibilitySummaryEntity summary;
  final List<SmartCompatibilityCheckItemEntity> checks;

  const SmartCompatibilityEntity({
    this.overallStatus = 'unknown',
    this.isCompatible = true,
    this.estimatedWattage = 0,
    this.recommendedPsuWattage = 0,
    this.summary = const SmartCompatibilitySummaryEntity(),
    this.checks = const [],
  });

  @override
  List<Object?> get props => [
        overallStatus,
        isCompatible,
        estimatedWattage,
        recommendedPsuWattage,
        summary,
        checks,
      ];
}
