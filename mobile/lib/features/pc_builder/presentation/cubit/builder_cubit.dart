import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/builder_component_entity.dart';
import '../../domain/repositories/builder_repository.dart';
import 'builder_state.dart';

class BuilderCubit extends Cubit<BuilderState> {
  final BuilderRepository repository;

  BuilderCubit({required this.repository}) : super(const BuilderState());

  @override
  void emit(BuilderState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<List<BuilderComponentEntity>> fetchSlotOptions(String slot) async {
    try {
      return await repository.getComponentsBySlot(slot);
    } catch (e) {
      return [];
    }
  }

  void selectComponent(String slot, BuilderComponentEntity component) {
    final updated = Map<String, BuilderComponentEntity>.from(state.selectedComponents);
    updated[slot] = component;

    emit(state.copyWith(
      selectedComponents: updated,
      clearErrorMessage: true,
      clearCartSyncSuccessMessage: true,
    ));

    _validateCurrentRig();
  }

  void removeComponent(String slot) {
    final updated = Map<String, BuilderComponentEntity>.from(state.selectedComponents);
    updated.remove(slot);

    if (updated.isEmpty) {
      emit(state.copyWith(
        selectedComponents: updated,
        clearCompatibility: true,
        clearErrorMessage: true,
        clearCartSyncSuccessMessage: true,
      ));
    } else {
      emit(state.copyWith(
        selectedComponents: updated,
        clearErrorMessage: true,
        clearCartSyncSuccessMessage: true,
      ));
      _validateCurrentRig();
    }
  }

  void clearRig() {
    emit(const BuilderState());
  }

  Future<void> _validateCurrentRig() async {
    final components = state.selectedComponents;
    if (components.isEmpty) {
      emit(state.copyWith(clearCompatibility: true));
      return;
    }

    emit(state.copyWith(isValidating: true));

    final map = <String, int>{};
    for (final entry in components.entries) {
      map[entry.key] = entry.value.id;
    }

    try {
      final result = await repository.validateRig(map);
      emit(state.copyWith(
        compatibility: result,
        isValidating: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isValidating: false,
        errorMessage: 'Validation error: $e',
      ));
    }
  }

  Future<void> saveRig(String title) async {
    if (state.selectedComponents.isEmpty) return;

    emit(state.copyWith(isSaving: true, clearErrorMessage: true, clearSavedShareCode: true));

    final map = <String, int>{};
    for (final entry in state.selectedComponents.entries) {
      map[entry.key] = entry.value.id;
    }

    try {
      final res = await repository.saveRig(title, map);
      final shareCode = res['share_code'] as String?;
      emit(state.copyWith(
        isSaving: false,
        lastSavedShareCode: shareCode,
      ));
    } on ServerException catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: 'Failed to save rig.'));
    }
  }

  Future<void> addRigToCart() async {
    if (state.selectedComponents.isEmpty) return;

    emit(state.copyWith(isAddingToCart: true, clearErrorMessage: true, clearCartSyncSuccessMessage: true));

    final ids = state.selectedComponents.values.map((c) => c.id).toList();

    try {
      final count = await repository.addRigToCart(ids);
      emit(state.copyWith(
        isAddingToCart: false,
        cartSyncSuccessMessage: '$count components added to cart!',
      ));
    } on ServerException catch (e) {
      emit(state.copyWith(isAddingToCart: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isAddingToCart: false, errorMessage: 'Failed to add components to cart.'));
    }
  }
}
