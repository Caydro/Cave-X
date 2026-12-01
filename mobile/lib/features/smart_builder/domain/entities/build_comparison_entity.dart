import 'package:equatable/equatable.dart';
import 'build_report_entity.dart';

class WorkloadDeltaEntity extends Equatable {
  final String workloadCode;
  final String name;
  final double scoreA;
  final double scoreB;
  final double delta;
  final String verdictA;
  final String verdictB;

  const WorkloadDeltaEntity({
    required this.workloadCode,
    required this.name,
    required this.scoreA,
    required this.scoreB,
    required this.delta,
    required this.verdictA,
    required this.verdictB,
  });

  @override
  List<Object?> get props => [
        workloadCode,
        name,
        scoreA,
        scoreB,
        delta,
        verdictA,
        verdictB,
      ];
}

class ComparisonDeltasEntity extends Equatable {
  final double overallScoreDelta;
  final int estimatedWattageDelta;
  final int totalMsrpUsdCentsDelta;
  final String winner; // build_a | build_b | tie
  final List<WorkloadDeltaEntity> workloads;

  const ComparisonDeltasEntity({
    required this.overallScoreDelta,
    required this.estimatedWattageDelta,
    required this.totalMsrpUsdCentsDelta,
    required this.winner,
    this.workloads = const [],
  });

  @override
  List<Object?> get props => [
        overallScoreDelta,
        estimatedWattageDelta,
        totalMsrpUsdCentsDelta,
        winner,
        workloads,
      ];
}

class BuildComparisonEntity extends Equatable {
  final BuildReportEntity buildA;
  final BuildReportEntity buildB;
  final ComparisonDeltasEntity deltas;

  const BuildComparisonEntity({
    required this.buildA,
    required this.buildB,
    required this.deltas,
  });

  @override
  List<Object?> get props => [buildA, buildB, deltas];
}
