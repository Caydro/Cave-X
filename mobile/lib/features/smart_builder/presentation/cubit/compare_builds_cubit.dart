import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'compare_builds_state.dart';

class CompareBuildsCubit extends Cubit<CompareBuildsState> {
  final SmartBuilderRepository repository;

  CompareBuildsCubit({required this.repository})
      : super(const CompareBuildsInitial());

  @override
  void emit(CompareBuildsState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> compare({
    required List<int> buildAIds,
    required List<int> buildBIds,
    String? workloadCode,
    String locale = 'en',
  }) async {
    if (buildAIds.isEmpty || buildBIds.isEmpty) {
      emit(const CompareBuildsError(
        message: 'Both builds must have at least one component to compare.',
      ));
      return;
    }

    emit(const CompareBuildsLoading());
    try {
      final comparison = await repository.compareBuilds(
        buildAIds: buildAIds,
        buildBIds: buildBIds,
        workloadCode: workloadCode,
        locale: locale,
      );
      if (isClosed) return;
      emit(CompareBuildsLoaded(comparison: comparison));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(CompareBuildsError(message: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(CompareBuildsError(message: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const CompareBuildsError(message: 'Failed to compare builds.'));
    }
  }
}
