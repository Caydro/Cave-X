import 'package:equatable/equatable.dart';
import '../../domain/entities/laptop_entity.dart';

abstract class LaptopFinderState extends Equatable {
  const LaptopFinderState();

  @override
  List<Object?> get props => [];
}

class LaptopFinderInitial extends LaptopFinderState {
  const LaptopFinderInitial();
}

class LaptopFinderLoading extends LaptopFinderState {
  final String? activeCategory;
  final String searchQuery;

  const LaptopFinderLoading({
    this.activeCategory,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [activeCategory, searchQuery];
}

class LaptopFinderError extends LaptopFinderState {
  final String message;
  final String? activeCategory;
  final String searchQuery;

  const LaptopFinderError({
    required this.message,
    this.activeCategory,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [message, activeCategory, searchQuery];
}

class LaptopFinderLoaded extends LaptopFinderState {
  final List<LaptopModelEntity> laptops;
  final String? activeCategory;
  final String searchQuery;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isLoadingDetail;
  final LaptopModelEntity? selectedLaptopDetail;
  final String? detailError;

  const LaptopFinderLoaded({
    required this.laptops,
    this.activeCategory,
    this.searchQuery = '',
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isLoadingDetail = false,
    this.selectedLaptopDetail,
    this.detailError,
  });

  LaptopFinderLoaded copyWith({
    List<LaptopModelEntity>? laptops,
    String? activeCategory,
    bool clearCategory = false,
    String? searchQuery,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isLoadingDetail,
    LaptopModelEntity? selectedLaptopDetail,
    bool clearSelectedDetail = false,
    String? detailError,
    bool clearDetailError = false,
  }) {
    return LaptopFinderLoaded(
      laptops: laptops ?? this.laptops,
      activeCategory:
          clearCategory ? null : (activeCategory ?? this.activeCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      selectedLaptopDetail: clearSelectedDetail
          ? null
          : (selectedLaptopDetail ?? this.selectedLaptopDetail),
      detailError:
          clearDetailError ? null : (detailError ?? this.detailError),
    );
  }

  @override
  List<Object?> get props => [
        laptops,
        activeCategory,
        searchQuery,
        nextCursor,
        hasMore,
        isLoadingMore,
        isLoadingDetail,
        selectedLaptopDetail,
        detailError,
      ];
}
