import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  final SmartBuilderRepository repository;

  ReportCubit({required this.repository}) : super(const ReportInitial());

  @override
  void emit(ReportState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> generateReport({
    required List<int> componentIds,
    int? laptopConfigurationId,
    String? workloadCode,
    String locale = 'en',
    bool forceRefresh = false,
  }) async {
    if (componentIds.isEmpty && laptopConfigurationId == null) {
      emit(const ReportError(message: 'Select at least one component first.'));
      return;
    }

    emit(const ReportLoading());
    try {
      final report = await repository.generateReport(
        componentIds: componentIds,
        laptopConfigurationId: laptopConfigurationId,
        workloadCode: workloadCode,
        locale: locale,
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;
      final defaultWorkload = workloadCode ??
          (report.workloads.isNotEmpty
              ? report.workloads.first.workloadCode
              : null);
      emit(ReportLoaded(
        report: report,
        selectedWorkloadCode: defaultWorkload,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(ReportError(message: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(ReportError(message: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const ReportError(message: 'Failed to generate build report.'));
    }
  }

  Future<void> loadSharedReport({
    required String shareToken,
    String locale = 'en',
  }) async {
    if (shareToken.trim().isEmpty) {
      emit(const ReportError(message: 'Invalid share token.'));
      return;
    }

    emit(const ReportLoading());
    try {
      final report = await repository.getReportByShareToken(
        shareToken: shareToken.trim(),
        locale: locale,
      );
      if (isClosed) return;
      final defaultWorkload = report.workloads.isNotEmpty
          ? report.workloads.first.workloadCode
          : null;
      emit(ReportLoaded(
        report: report,
        selectedWorkloadCode: defaultWorkload,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(ReportError(message: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(ReportError(message: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const ReportError(message: 'Failed to load shared build report.'));
    }
  }

  void selectWorkload(String workloadCode) {
    final current = state;
    if (current is! ReportLoaded) return;
    emit(current.copyWith(selectedWorkloadCode: workloadCode));
  }
}
