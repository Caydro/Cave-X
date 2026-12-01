import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';

import '../../domain/repositories/hardware_explorer_repository.dart';
import 'hardware_detail_state.dart';

class HardwareDetailCubit extends Cubit<HardwareDetailState> {
  final HardwareExplorerRepository repository;

  HardwareDetailCubit({required this.repository})
      : super(const HardwareDetailInitial());

  Future<void> loadDetail({
    required String typeCode,
    required String slug,
  }) async {
    emit(const HardwareDetailLoading());

    try {
      final component = await repository.getComponentDetail(
        typeCode: typeCode,
        slug: slug,
      );
      if (isClosed) return;

      if (component.displayName.isEmpty && component.slug.isEmpty) {
        emit(const HardwareDetailEmpty());
        return;
      }

      emit(HardwareDetailLoaded(
        component: component,
        isLoadingSimilar: true,
      ));

      try {
        final similar = await repository.getSimilarComponents(
          componentId: component.id,
          limit: 8,
        );
        if (isClosed) return;
        final current = state;
        if (current is HardwareDetailLoaded) {
          emit(current.copyWith(
            similarComponents: similar.items
                .where((item) => item.id != component.id)
                .toList(),
            isLoadingSimilar: false,
          ));
        }
      } catch (_) {
        if (isClosed) return;
        final current = state;
        if (current is HardwareDetailLoaded) {
          emit(current.copyWith(isLoadingSimilar: false));
        }
      }
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(HardwareDetailError(e.message));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(HardwareDetailError(e.message));
    } catch (e) {
      if (isClosed) return;
      emit(HardwareDetailError(e.toString()));
    }
  }
}
