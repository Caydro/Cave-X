import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../domain/entities/software_compatibility_entity.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'can_i_run_it_state.dart';

class CanIRunItCubit extends Cubit<CanIRunItState> {
  final SmartBuilderRepository repository;

  Timer? _searchDebounce;

  CanIRunItCubit({required this.repository}) : super(const CanIRunItState());

  static const List<({String? code, String label})> kinds = [
    (code: null, label: 'All'),
    (code: 'game', label: 'Games'),
    (code: 'creative', label: 'Creative'),
    (code: 'dev', label: 'Dev'),
    (code: 'cad', label: 'CAD'),
    (code: 'ai', label: 'AI / ML'),
    (code: 'office', label: 'Office'),
  ];

  @override
  void emit(CanIRunItState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  Future<void> init({
    List<int> componentIds = const [],
    int? laptopConfigurationId,
    String? targetLabel,
  }) async {
    emit(state.copyWith(
      componentIds: componentIds,
      laptopConfigurationId: laptopConfigurationId,
      targetLabel: targetLabel,
    ));
    await loadSoftware();
  }

  Future<void> selectKind(String? kind) async {
    final normalized = (kind == null || kind.isEmpty) ? null : kind;
    if (state.activeKind == normalized) return;
    emit(state.copyWith(
      activeKind: normalized,
      clearKind: normalized == null,
    ));
    await loadSoftware();
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    final trimmed = query.trim();
    emit(state.copyWith(searchQuery: trimmed));
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      loadSoftware();
    });
  }

  Future<void> searchNow(String query) async {
    _searchDebounce?.cancel();
    emit(state.copyWith(searchQuery: query.trim()));
    await loadSoftware();
  }

  Future<void> loadSoftware() async {
    emit(state.copyWith(
      isLoadingSoftware: true,
      clearSoftwareError: true,
    ));

    try {
      final page = await repository.getSoftwareTitles(
        kind: state.activeKind,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );
      if (isClosed) return;
      emit(state.copyWith(
        softwareList: page.items,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoadingSoftware: false,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSoftware: false,
        softwareError: e.message,
      ));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSoftware: false,
        softwareError: e.message,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSoftware: false,
        softwareError: 'Failed to load software catalog.',
      ));
    }
  }

  Future<void> loadMoreSoftware() async {
    if (!state.hasMore || state.isLoadingMore || state.nextCursor == null) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await repository.getSoftwareTitles(
        kind: state.activeKind,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        cursor: state.nextCursor,
      );
      if (isClosed) return;
      emit(state.copyWith(
        softwareList: [...state.softwareList, ...page.items],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoadingMore: false,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> checkCompatibility(SoftwareTitleEntity software) async {
    if (!state.hasHardwareTarget) {
      emit(state.copyWith(
        selectedSoftware: software,
        checkError:
            'Select a PC build in Smart Builder or a Laptop configuration first.',
      ));
      return;
    }

    emit(state.copyWith(
      selectedSoftware: software,
      isChecking: true,
      clearCheckError: true,
      clearCheckResult: true,
    ));

    try {
      final result = await repository.checkCanIRun(
        componentIds: state.componentIds,
        laptopConfigurationId: state.laptopConfigurationId,
        softwareId: software.id,
      );
      if (isClosed) return;
      emit(state.copyWith(
        isChecking: false,
        checkResult: result,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isChecking: false,
        checkError: e.message,
      ));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isChecking: false,
        checkError: e.message,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        isChecking: false,
        checkError: 'Failed to check software compatibility.',
      ));
    }
  }
}
