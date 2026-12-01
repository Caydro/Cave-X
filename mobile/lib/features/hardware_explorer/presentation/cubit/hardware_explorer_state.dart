import 'package:equatable/equatable.dart';
import '../../domain/entities/hardware_component_entity.dart';
import '../../domain/entities/hardware_facets_entity.dart';
import '../../domain/entities/hardware_type_entity.dart';

abstract class HardwareExplorerState extends Equatable {
  const HardwareExplorerState();

  @override
  List<Object?> get props => [];
}

class HardwareExplorerInitial extends HardwareExplorerState {
  const HardwareExplorerInitial();
}

class HardwareExplorerLoading extends HardwareExplorerState {
  final String activeTypeCode;
  final List<HardwareTypeEntity> types;

  const HardwareExplorerLoading({
    this.activeTypeCode = 'cpu',
    this.types = const [],
  });

  @override
  List<Object?> get props => [activeTypeCode, types];
}

class HardwareExplorerEmpty extends HardwareExplorerState {
  final String activeTypeCode;
  final List<HardwareTypeEntity> types;
  final HardwareFacetsEntity facets;
  final String searchQuery;
  final String sort;
  final int? releaseYear;
  final int? manufacturerId;
  final String? segment;
  final List<HardwareComponentEntity> selectedForCompare;

  const HardwareExplorerEmpty({
    required this.activeTypeCode,
    this.types = const [],
    this.facets = const HardwareFacetsEntity(),
    this.searchQuery = '',
    this.sort = 'newest',
    this.releaseYear,
    this.manufacturerId,
    this.segment,
    this.selectedForCompare = const [],
  });

  bool get hasActiveFilters =>
      releaseYear != null || manufacturerId != null || segment != null;

  @override
  List<Object?> get props => [
        activeTypeCode,
        types,
        facets,
        searchQuery,
        sort,
        releaseYear,
        manufacturerId,
        segment,
        selectedForCompare,
      ];
}

class HardwareExplorerLoaded extends HardwareExplorerState {
  final String activeTypeCode;
  final List<HardwareTypeEntity> types;
  final HardwareFacetsEntity facets;
  final List<HardwareComponentEntity> components;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String sort;
  final int? releaseYear;
  final int? manufacturerId;
  final String? segment;
  final List<HardwareComponentEntity> selectedForCompare;

  const HardwareExplorerLoaded({
    required this.activeTypeCode,
    this.types = const [],
    this.facets = const HardwareFacetsEntity(),
    required this.components,
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.sort = 'newest',
    this.releaseYear,
    this.manufacturerId,
    this.segment,
    this.selectedForCompare = const [],
  });

  bool get hasActiveFilters =>
      releaseYear != null || manufacturerId != null || segment != null;

  int get activeFilterCount =>
      (releaseYear != null ? 1 : 0) +
      (manufacturerId != null ? 1 : 0) +
      (segment != null ? 1 : 0);

  HardwareExplorerLoaded copyWith({
    String? activeTypeCode,
    List<HardwareTypeEntity>? types,
    HardwareFacetsEntity? facets,
    List<HardwareComponentEntity>? components,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? sort,
    int? releaseYear,
    bool clearReleaseYear = false,
    int? manufacturerId,
    bool clearManufacturerId = false,
    String? segment,
    bool clearSegment = false,
    List<HardwareComponentEntity>? selectedForCompare,
  }) {
    return HardwareExplorerLoaded(
      activeTypeCode: activeTypeCode ?? this.activeTypeCode,
      types: types ?? this.types,
      facets: facets ?? this.facets,
      components: components ?? this.components,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      sort: sort ?? this.sort,
      releaseYear: clearReleaseYear ? null : (releaseYear ?? this.releaseYear),
      manufacturerId:
          clearManufacturerId ? null : (manufacturerId ?? this.manufacturerId),
      segment: clearSegment ? null : (segment ?? this.segment),
      selectedForCompare: selectedForCompare ?? this.selectedForCompare,
    );
  }

  @override
  List<Object?> get props => [
        activeTypeCode,
        types,
        facets,
        components,
        nextCursor,
        hasMore,
        isLoadingMore,
        searchQuery,
        sort,
        releaseYear,
        manufacturerId,
        segment,
        selectedForCompare,
      ];
}

class HardwareExplorerError extends HardwareExplorerState {
  final String message;
  final String activeTypeCode;
  final List<HardwareTypeEntity> types;

  const HardwareExplorerError({
    required this.message,
    this.activeTypeCode = 'cpu',
    this.types = const [],
  });

  @override
  List<Object?> get props => [message, activeTypeCode, types];
}
