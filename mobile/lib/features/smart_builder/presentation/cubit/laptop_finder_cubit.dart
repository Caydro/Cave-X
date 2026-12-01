import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import '../../domain/entities/laptop_entity.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import 'laptop_finder_state.dart';

class LaptopFinderCubit extends Cubit<LaptopFinderState> {
  final SmartBuilderRepository repository;

  Timer? _searchDebounce;
  String? _activeCategory;
  String _searchQuery = '';
  int? _ramGb;
  int? _minRefreshHz;
  double? _maxWeightKg;

  LaptopFinderCubit({required this.repository})
      : super(const LaptopFinderInitial());

  static const List<({String? code, String label})> categories = [
    (code: null, label: 'All'),
    (code: 'gaming', label: 'Gaming'),
    (code: 'creator', label: 'Creator'),
    (code: 'ultrabook', label: 'Ultrabook'),
    (code: 'workstation', label: 'Workstation'),
    (code: 'budget', label: 'Budget'),
  ];

  String? get activeCategory => _activeCategory;
  String get searchQuery => _searchQuery;

  @override
  void emit(LaptopFinderState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  Future<void> loadInitial({String? category}) async {
    if (category != null) {
      _activeCategory = category.isEmpty ? null : category;
    }
    await _fetchPage(emitLoading: true);
  }

  Future<void> selectCategory(String? category) async {
    final normalized = (category == null || category.isEmpty) ? null : category;
    if (_activeCategory == normalized && state is LaptopFinderLoaded) return;
    _activeCategory = normalized;
    await _fetchPage(emitLoading: true);
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchQuery = query.trim();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      _fetchPage(emitLoading: true);
    });
  }

  Future<void> searchNow(String query) async {
    _searchDebounce?.cancel();
    _searchQuery = query.trim();
    await _fetchPage(emitLoading: true);
  }

  Future<void> applyQuickFilters({
    int? ramGb,
    int? minRefreshHz,
    double? maxWeightKg,
  }) async {
    _ramGb = ramGb;
    _minRefreshHz = minRefreshHz;
    _maxWeightKg = maxWeightKg;
    await _fetchPage(emitLoading: true);
  }

  Future<void> _fetchPage({required bool emitLoading}) async {
    if (emitLoading) {
      emit(LaptopFinderLoading(
        activeCategory: _activeCategory,
        searchQuery: _searchQuery,
      ));
    }

    try {
      final page = await repository.getLaptops(
        category: _activeCategory,
        ramGb: _ramGb,
        minRefreshHz: _minRefreshHz,
        maxWeightKg: _maxWeightKg,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
      );
      if (isClosed) return;
      emit(LaptopFinderLoaded(
        laptops: page.items,
        activeCategory: _activeCategory,
        searchQuery: _searchQuery,
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(LaptopFinderError(
        message: e.message,
        activeCategory: _activeCategory,
        searchQuery: _searchQuery,
      ));
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(LaptopFinderError(
        message: e.message,
        activeCategory: _activeCategory,
        searchQuery: _searchQuery,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(LaptopFinderError(
        message: 'Failed to load laptops.',
        activeCategory: _activeCategory,
        searchQuery: _searchQuery,
      ));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! LaptopFinderLoaded) return;
    if (!current.hasMore ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    try {
      final page = await repository.getLaptops(
        category: _activeCategory,
        ramGb: _ramGb,
        minRefreshHz: _minRefreshHz,
        maxWeightKg: _maxWeightKg,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
        cursor: current.nextCursor,
      );
      if (isClosed) return;
      emit(current.copyWith(
        laptops: [...current.laptops, ...page.items],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoadingMore: false,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> loadLaptopDetail(LaptopModelEntity laptop) async {
    final current = state;
    if (current is! LaptopFinderLoaded) return;

    emit(current.copyWith(
      isLoadingDetail: true,
      selectedLaptopDetail: laptop,
      clearDetailError: true,
    ));

    try {
      final detail = await repository.getLaptopDetail(slug: laptop.slug);
      if (isClosed) return;
      final latest = state;
      if (latest is LaptopFinderLoaded) {
        emit(latest.copyWith(
          isLoadingDetail: false,
          selectedLaptopDetail: detail,
          clearDetailError: true,
        ));
      }
    } on ServerException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is LaptopFinderLoaded) {
        emit(latest.copyWith(isLoadingDetail: false, detailError: e.message));
      }
    } on NetworkException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is LaptopFinderLoaded) {
        emit(latest.copyWith(isLoadingDetail: false, detailError: e.message));
      }
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is LaptopFinderLoaded) {
        emit(latest.copyWith(
          isLoadingDetail: false,
          detailError: 'Failed to load laptop configurations.',
        ));
      }
    }
  }
}
