import 'package:equatable/equatable.dart';
import '../../domain/entities/build_report_entity.dart';

abstract class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object?> get props => [];
}

class ReportInitial extends ReportState {
  const ReportInitial();
}

class ReportLoading extends ReportState {
  const ReportLoading();
}

class ReportError extends ReportState {
  final String message;

  const ReportError({required this.message});

  @override
  List<Object?> get props => [message];
}

class ReportLoaded extends ReportState {
  final BuildReportEntity report;
  final String? selectedWorkloadCode;

  const ReportLoaded({
    required this.report,
    this.selectedWorkloadCode,
  });

  ReportWorkloadEntity? get selectedWorkload {
    if (report.workloads.isEmpty) return null;
    if (selectedWorkloadCode != null) {
      for (final w in report.workloads) {
        if (w.workloadCode == selectedWorkloadCode) return w;
      }
    }
    return report.workloads.first;
  }

  ReportLoaded copyWith({
    BuildReportEntity? report,
    String? selectedWorkloadCode,
  }) {
    return ReportLoaded(
      report: report ?? this.report,
      selectedWorkloadCode: selectedWorkloadCode ?? this.selectedWorkloadCode,
    );
  }

  @override
  List<Object?> get props => [report, selectedWorkloadCode];
}
