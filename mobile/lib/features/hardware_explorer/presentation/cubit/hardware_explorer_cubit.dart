import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/errors/exceptions.dart';

import '../../domain/entities/hardware_component_entity.dart';
import '../../domain/entities/hardware_facets_entity.dart';
import '../../domain/entities/hardware_type_entity.dart';
import '../../domain/repositories/hardware_explorer_repository.dart';
import 'hardware_explorer_state.dart';

class HardwareExplorerCubit extends Cubit<HardwareExplorerState> {
  final HardwareExplorerRepository repository;

  static const List<HardwareTypeEntity> defaultTypes = [
    HardwareTypeEntity(id: 1, code: 'cpu', name: 'CPU', slug: 'cpu', count: 0),
    HardwareTypeEntity(id: 2, code: 'gpu', name: 'GPU', slug: 'gpu', count: 0),
    HardwareTypeEntity(id: 3, code: 'ram', name: 'RAM', slug: 'ram', count: 0),
    HardwareTypeEntity(
        id: 4, code: 'storage', name: 'Storage', slug: 'storage', count: 0),
    HardwareTypeEntity(
        id: 5,
        code: 'motherboard',
        name: 'Motherboard',
        slug: 'motherboard',
        count: 0),
    HardwareTypeEntity(id: 6, code: 'psu', name: 'PSU', slug: 'psu', count: 0),
    HardwareTypeEntity(id: 7, code: 'case', name: 'Case', slug: 'case', count: 0),
    HardwareTypeEntity(
        id: 8, code: 'cooler', name: 'Cooler', slug: 'cooler', count: 0),
    HardwareTypeEntity(
        id: 9, code: 'monitor', name: 'Monitor', slug: 'monitor', count: 0),
  ];

  Timer? _searchDebounce;
  List<HardwareTypeEntity> _types = defaultTypes;
  HardwareFacetsEntity _facets = const HardwareFacetsEntity();
  String _activeTypeCode = 'cpu';
  String _searchQuery = '';
  String _sort = 'newest';
  int? _releaseYear;
  int? _manufacturerId;
  String? _segment;
  List<HardwareComponentEntity> _selectedForCompare = [];

  HardwareExplorerCubit({required this.repository})
      : super(const HardwareExplorerInitial());

  String get activeTypeCode => _activeTypeCode;
  List<HardwareTypeEntity> get types => _types;
  HardwareFacetsEntity get facets => _facets;
  String get searchQuery => _searchQuery;
  String get sort => _sort;
  int? get releaseYear => _releaseYear;
  int? get manufacturerId => _manufacturerId;
  String? get segment => _segment;
  List<HardwareComponentEntity> get selectedForCompare => _selectedForCompare;

  Future<void> loadInitial({String? initialType}) async {
    if (initialType != null && initialType.isNotEmpty) {
      _activeTypeCode = initialType;
    }
    emit(HardwareExplorerLoading(
      activeTypeCode: _activeTypeCode,
      types: _types,
    ));

    try {
      final fetchedTypes = await repository.getTypes();
      if (isClosed) return;
      if (fetchedTypes.isNotEmpty) {
        _types = fetchedTypes;
        if (!_types.any((t) => t.code == _activeTypeCode)) {
          _activeTypeCode = _types.first.code;
        }
      }
    } catch (_) {
      // Fall back to defaultTypes if types endpoint fails or is empty
    }

    await _loadFacetsAndComponents(emitLoading: false);
  }

  Future<void> selectType(String typeCode) async {
    if (_activeTypeCode == typeCode &&
        state is HardwareExplorerLoaded &&
        _searchQuery.isEmpty) {
      return;
    }
    _activeTypeCode = typeCode;
    _releaseYear = null;
    _manufacturerId = null;
    _segment = null;
    await _loadFacetsAndComponents();
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchQuery = query.trim();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      _fetchComponents();
    });
  }

  Future<void> applyFilters({
    int? releaseYear,
    int? manufacturerId,
    String? segment,
  }) async {
    _releaseYear = releaseYear;
    _manufacturerId = manufacturerId;
    _segment = segment;
    await _fetchComponents();
  }

  Future<void> clearFilters() async {
    _releaseYear = null;
    _manufacturerId = null;
    _segment = null;
    await _fetchComponents();
  }

  Future<void> setSort(String sort) async {
    if (_sort == sort) return;
    _sort = sort;
    await _fetchComponents();
  }

  void toggleCompareSelection(HardwareComponentEntity component) {
    final exists = _selectedForCompare.any((c) => c.id == component.id);
    if (exists) {
      _selectedForCompare =
          _selectedForCompare.where((c) => c.id != component.id).toList();
    } else {
      if (_selectedForCompare.length >= 3) {
        _selectedForCompare = [..._selectedForCompare.sublist(1), component];
      } else {
        _selectedForCompare = [..._selectedForCompare, component];
      }
    }

    final current = state;
    if (current is HardwareExplorerLoaded) {
      emit(current.copyWith(selectedForCompare: _selectedForCompare));
    } else if (current is HardwareExplorerEmpty) {
      emit(HardwareExplorerEmpty(
        activeTypeCode: current.activeTypeCode,
        types: current.types,
        facets: current.facets,
        searchQuery: current.searchQuery,
        sort: current.sort,
        releaseYear: current.releaseYear,
        manufacturerId: current.manufacturerId,
        segment: current.segment,
        selectedForCompare: _selectedForCompare,
      ));
    }
  }

  void clearCompareSelection() {
    _selectedForCompare = [];
    final current = state;
    if (current is HardwareExplorerLoaded) {
      emit(current.copyWith(selectedForCompare: const []));
    } else if (current is HardwareExplorerEmpty) {
      emit(HardwareExplorerEmpty(
        activeTypeCode: current.activeTypeCode,
        types: current.types,
        facets: current.facets,
        searchQuery: current.searchQuery,
        sort: current.sort,
        releaseYear: current.releaseYear,
        manufacturerId: current.manufacturerId,
        segment: current.segment,
        selectedForCompare: const [],
      ));
    }
  }

  Future<void> retry() async {
    await _loadFacetsAndComponents(emitLoading: false);
  }

  Future<void> _loadFacetsAndComponents({bool emitLoading = true}) async {
    if (emitLoading) {
      emit(HardwareExplorerLoading(
        activeTypeCode: _activeTypeCode,
        types: _types,
      ));
    }

    try {
      _facets = await repository.getFacets(_activeTypeCode);
    } catch (_) {
      _facets = const HardwareFacetsEntity();
    }
    if (isClosed) return;

    await _fetchComponents(emitLoading: false);
  }

  Future<void> _fetchComponents({bool emitLoading = true}) async {
    if (emitLoading) {
      emit(HardwareExplorerLoading(
        activeTypeCode: _activeTypeCode,
        types: _types,
      ));
    }

    try {
      final result = _searchQuery.isNotEmpty
          ? await repository.searchHardware(
              query: _searchQuery,
              typeCode: _activeTypeCode,
            )
          : await repository.getComponentsByType(
              typeCode: _activeTypeCode,
              sort: _sort,
              releaseYear: _releaseYear,
              manufacturerId: _manufacturerId,
              segment: _segment,
            );

      if (isClosed) return;

      if (result.items.isEmpty) {
        emit(HardwareExplorerEmpty(
          activeTypeCode: _activeTypeCode,
          types: _types,
          facets: _facets,
          searchQuery: _searchQuery,
          sort: _sort,
          releaseYear: _releaseYear,
          manufacturerId: _manufacturerId,
          segment: _segment,
          selectedForCompare: _selectedForCompare,
        ));
      } else {
        emit(HardwareExplorerLoaded(
          activeTypeCode: _activeTypeCode,
          types: _types,
          facets: _facets,
          components: result.items,
          nextCursor: result.nextCursor,
          hasMore: result.hasMore,
          searchQuery: _searchQuery,
          sort: _sort,
          releaseYear: _releaseYear,
          manufacturerId: _manufacturerId,
          segment: _segment,
          selectedForCompare: _selectedForCompare,
        ));
      }
    } on NetworkException catch (e) {
      if (isClosed) return;
      emit(HardwareExplorerError(
        message: e.message,
        activeTypeCode: _activeTypeCode,
        types: _types,
      ));
    } on ServerException catch (e) {
      if (isClosed) return;
      emit(HardwareExplorerError(
        message: e.message,
        activeTypeCode: _activeTypeCode,
        types: _types,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(HardwareExplorerError(
        message: e.toString(),
        activeTypeCode: _activeTypeCode,
        types: _types,
      ));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! HardwareExplorerLoaded ||
        current.isLoadingMore ||
        !current.hasMore ||
        current.nextCursor == null ||
        current.nextCursor!.isEmpty) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));

    try {
      final result = _searchQuery.isNotEmpty
          ? await repository.searchHardware(
              query: _searchQuery,
              typeCode: _activeTypeCode,
              cursor: current.nextCursor,
            )
          : await repository.getComponentsByType(
              typeCode: _activeTypeCode,
              cursor: current.nextCursor,
              sort: _sort,
              releaseYear: _releaseYear,
              manufacturerId: _manufacturerId,
              segment: _segment,
            );

      if (isClosed) return;

      final existingIds = current.components.map((c) => c.id).toSet();
      final deduplicated = result.items
          .where((item) => !existingIds.contains(item.id))
          .toList();

      emit(current.copyWith(
        components: [...current.components, ...deduplicated],
        nextCursor: result.nextCursor,
        clearNextCursor: result.nextCursor == null,
        hasMore: result.hasMore,
        isLoadingMore: false,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
