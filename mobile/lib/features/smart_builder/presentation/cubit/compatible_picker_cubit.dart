import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'compatible_picker_state.dart';

class CompatiblePickerCubit extends Cubit<CompatiblePickerState> {
  final SmartBuilderRepository repository;

  Timer? _searchDebounce;
  String _typeCode = 'cpu';
  List<int> _compatibleWithIds = const [];
  String _sort = 'newest';
  String _searchQuery = '';

  CompatiblePickerCubit({required this.repository})
      : super(const CompatiblePickerInitial());

  @override
  void emit(CompatiblePickerState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  String get sort => _sort;
  String get searchQuery => _searchQuery;

  Future<void> loadInitial({
    required String typeCode,
    List<int> compatibleWithIds = const [],
  }) async {
    _typeCode = typeCode;
    _compatibleWithIds = List<int>.from(compatibleWithIds);
    await _fetchFirstPage();
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _searchQuery = query.trim();
      _fetchFirstPage();
    });
  }

  Future<void> setSort(String sort) async {
    if (_sort == sort) return;
    _sort = sort;
    await _fetchFirstPage();
  }

  Future<void> _fetchFirstPage() async {
    emit(const CompatiblePickerLoading());
    try {
      final page = await repository.getCompatibleComponents(
        typeCode: _typeCode,
        compatibleWithIds: _compatibleWithIds,
        sort: _sort,
        searchQuery: _searchQuery,
      );
      if (isClosed) return;

      final filtered = _applyLocalSearchFallback(page.items);
      if (filtered.isEmpty) {
        emit(CompatiblePickerEmpty(searchQuery: _searchQuery));
        return;
      }

      emit(CompatiblePickerLoaded(
        items: filtered,
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
        sort: _sort,
        searchQuery: _searchQuery,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(CompatiblePickerError(message: e.message));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(CompatiblePickerError(message: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const CompatiblePickerError(
        message: 'Failed to load compatible components.',
      ));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! CompatiblePickerLoaded) return;
    if (!current.hasMore ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    try {
      final page = await repository.getCompatibleComponents(
        typeCode: _typeCode,
        compatibleWithIds: _compatibleWithIds,
        cursor: current.nextCursor,
        sort: _sort,
        searchQuery: _searchQuery,
      );
      if (isClosed) return;

      final combined = [
        ...current.items,
        ..._applyLocalSearchFallback(page.items),
      ];
      emit(current.copyWith(
        items: combined,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoadingMore: false,
      ));
    } on ServerException catch (_) {
      if (isClosed) return;
      emit(current.copyWith(isLoadingMore: false));
    } on NetworkException catch (_) {
      if (isClosed) return;
      emit(current.copyWith(isLoadingMore: false));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  List<HardwareComponentEntity> _applyLocalSearchFallback(
    List<HardwareComponentEntity> items,
  ) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      final nameMatch = item.displayName.toLowerCase().contains(q);
      final mfrMatch =
          (item.manufacturerName ?? '').toLowerCase().contains(q);
      return nameMatch || mfrMatch;
    }).toList();
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
