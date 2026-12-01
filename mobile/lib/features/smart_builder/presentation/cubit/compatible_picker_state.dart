import 'package:equatable/equatable.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';

abstract class CompatiblePickerState extends Equatable {
  const CompatiblePickerState();

  @override
  List<Object?> get props => [];
}

class CompatiblePickerInitial extends CompatiblePickerState {
  const CompatiblePickerInitial();
}

class CompatiblePickerLoading extends CompatiblePickerState {
  const CompatiblePickerLoading();
}

class CompatiblePickerEmpty extends CompatiblePickerState {
  final String searchQuery;

  const CompatiblePickerEmpty({this.searchQuery = ''});

  @override
  List<Object?> get props => [searchQuery];
}

class CompatiblePickerError extends CompatiblePickerState {
  final String message;

  const CompatiblePickerError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CompatiblePickerLoaded extends CompatiblePickerState {
  final List<HardwareComponentEntity> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final String sort;
  final String searchQuery;

  const CompatiblePickerLoaded({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.sort = 'newest',
    this.searchQuery = '',
  });

  CompatiblePickerLoaded copyWith({
    List<HardwareComponentEntity>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    String? sort,
    String? searchQuery,
  }) {
    return CompatiblePickerLoaded(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        items,
        nextCursor,
        hasMore,
        isLoadingMore,
        sort,
        searchQuery,
      ];
}
