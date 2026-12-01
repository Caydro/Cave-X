import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../../domain/entities/saved_user_build_entity.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'smart_builder_state.dart';

class SmartBuilderCubit extends Cubit<SmartBuilderState> {
  final SmartBuilderRepository repository;

  static const List<String> slots = [
    'cpu',
    'motherboard',
    'ram',
    'gpu',
    'storage',
    'psu',
    'case',
    'cooler',
  ];

  SmartBuilderCubit({required this.repository})
      : super(const SmartBuilderState());

  @override
  void emit(SmartBuilderState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  void setMode(SmartBuilderMode mode) {
    if (state.mode == mode) return;
    emit(state.copyWith(mode: mode, clearError: true, clearSuccess: true));
  }

  void selectWorkload(String? workloadCode) {
    if (workloadCode == null || workloadCode == state.selectedWorkloadCode) {
      emit(state.copyWith(clearWorkload: true, clearError: true, clearSuccess: true));
    } else {
      emit(state.copyWith(
        selectedWorkloadCode: workloadCode,
        clearError: true,
        clearSuccess: true,
      ));
    }
  }

  Future<void> selectPart(String slot, HardwareComponentEntity component) async {
    final updated = Map<String, HardwareComponentEntity>.from(state.selectedParts);
    updated[slot] = component;
    emit(state.copyWith(
      selectedParts: updated,
      clearError: true,
      clearSuccess: true,
    ));
    await _runCompatibilityCheck();
  }

  Future<void> removePart(String slot) async {
    if (!state.selectedParts.containsKey(slot)) return;
    final updated = Map<String, HardwareComponentEntity>.from(state.selectedParts);
    updated.remove(slot);
    emit(state.copyWith(
      selectedParts: updated,
      clearCompatibility: updated.isEmpty,
      clearError: true,
      clearSuccess: true,
    ));
    if (updated.isNotEmpty) {
      await _runCompatibilityCheck();
    }
  }

  void clearAll() {
    emit(SmartBuilderState(
      mode: state.mode,
      selectedWorkloadCode: state.selectedWorkloadCode,
      savedBuilds: state.savedBuilds,
    ));
  }

  List<int> compatibleWithIdsForSlot(String slot) {
    return state.selectedParts.entries
        .where((e) => e.key != slot)
        .map((e) => e.value.id)
        .toList();
  }

  Future<void> _runCompatibilityCheck() async {
    final ids = state.selectedComponentIds;
    if (ids.isEmpty) {
      emit(state.copyWith(
        clearCompatibility: true,
        isCheckingCompatibility: false,
      ));
      return;
    }

    emit(state.copyWith(isCheckingCompatibility: true, clearError: true));
    try {
      final result = await repository.checkCompatibility(componentIds: ids);
      if (isClosed) return;
      emit(state.copyWith(
        compatibility: result,
        isCheckingCompatibility: false,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isCheckingCompatibility: false,
        errorMessage: e.message,
      ));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isCheckingCompatibility: false,
        errorMessage: e.message,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        isCheckingCompatibility: false,
        errorMessage: 'Failed to check compatibility.',
      ));
    }
  }

  Future<void> loadSavedBuilds() async {
    emit(state.copyWith(isLoadingSavedBuilds: true, clearError: true));
    try {
      final builds = await repository.getSavedBuilds();
      if (isClosed) return;
      emit(state.copyWith(
        savedBuilds: builds,
        isLoadingSavedBuilds: false,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSavedBuilds: false,
        errorMessage: e.message,
      ));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSavedBuilds: false,
        errorMessage: e.message,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingSavedBuilds: false,
        errorMessage: 'Unable to load saved builds.',
      ));
    }
  }

  Future<void> saveBuild({
    required String name,
    bool isPublic = false,
  }) async {
    if (state.selectedParts.isEmpty) {
      emit(state.copyWith(errorMessage: 'Add at least one component before saving.'));
      return;
    }

    emit(state.copyWith(
      isSavingBuild: true,
      clearError: true,
      clearSuccess: true,
    ));

    final items = state.selectedParts.entries
        .map((e) => {
              'slot': e.key,
              'component_id': e.value.id,
              'quantity': 1,
            })
        .toList();

    try {
      final active = state.activeSavedBuild;
      final saved = active != null
          ? await repository.updateBuild(
              buildId: active.id,
              name: name,
              kind: state.mode.apiValue,
              items: items,
              isPublic: isPublic,
            )
          : await repository.createBuild(
              name: name,
              kind: state.mode.apiValue,
              items: items,
              isPublic: isPublic,
            );

      if (isClosed) return;
      final updatedList = [
        saved,
        ...state.savedBuilds.where((b) => b.id != saved.id),
      ];
      emit(state.copyWith(
        isSavingBuild: false,
        activeSavedBuild: saved,
        savedBuilds: updatedList,
        successMessage: 'Build "${saved.name}" saved',
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isSavingBuild: false, errorMessage: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isSavingBuild: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        isSavingBuild: false,
        errorMessage: 'Failed to save build.',
      ));
    }
  }

  Future<void> applySavedBuild(SavedUserBuildEntity build) async {
    final mapped = <String, HardwareComponentEntity>{};
    for (final item in build.items) {
      if (item.component != null) {
        mapped[item.slot] = item.component!;
      }
    }
    emit(state.copyWith(
      mode: SmartBuilderMode.fromApi(build.kind),
      selectedParts: mapped,
      activeSavedBuild: build,
      clearCompatibility: mapped.isEmpty,
      clearError: true,
      successMessage: 'Loaded "${build.name}"',
    ));
    if (mapped.isNotEmpty) {
      await _runCompatibilityCheck();
    }
  }

  Future<void> deleteSavedBuild(int buildId) async {
    try {
      await repository.deleteBuild(buildId: buildId);
      if (isClosed) return;
      final remaining =
          state.savedBuilds.where((b) => b.id != buildId).toList();
      final clearActive = state.activeSavedBuild?.id == buildId;
      emit(state.copyWith(
        savedBuilds: remaining,
        clearActiveSavedBuild: clearActive,
        successMessage: 'Build deleted',
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: 'Failed to delete build.'));
    }
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
