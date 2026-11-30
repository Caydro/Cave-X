import 'package:equatable/equatable.dart';

class CompatibilityCheckEntity extends Equatable {
  final String key;
  final String status; // pass, warning, error, info
  final String title;
  final String description;

  const CompatibilityCheckEntity({
    required this.key,
    required this.status,
    required this.title,
    required this.description,
  });

  bool get isPass => status == 'pass';
  bool get isError => status == 'error';
  bool get isWarning => status == 'warning';
  bool get isInfo => status == 'info';

  @override
  List<Object?> get props => [key, status, title, description];
}

class CompatibilityResultEntity extends Equatable {
  final bool isCompatible;
  final int totalPricePiastres;
  final int totalTdpWatts;
  final int recommendedPsuWatts;
  final int psuLoadPercentage;
  final int populatedSlotsCount;
  final List<CompatibilityCheckEntity> checks;

  const CompatibilityResultEntity({
    required this.isCompatible,
    required this.totalPricePiastres,
    required this.totalTdpWatts,
    required this.recommendedPsuWatts,
    required this.psuLoadPercentage,
    required this.populatedSlotsCount,
    required this.checks,
  });

  double get totalPriceInEgp => totalPricePiastres / 100.0;

  @override
  List<Object?> get props => [
        isCompatible,
        totalPricePiastres,
        totalTdpWatts,
        recommendedPsuWatts,
        psuLoadPercentage,
        populatedSlotsCount,
        checks,
      ];
}
