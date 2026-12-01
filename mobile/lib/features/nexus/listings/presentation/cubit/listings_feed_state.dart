import 'package:equatable/equatable.dart';
import '../../domain/entities/listing_entity.dart';

abstract class ListingsFeedState extends Equatable {
  const ListingsFeedState();

  @override
  List<Object?> get props => [];
}

class ListingsFeedInitial extends ListingsFeedState {
  const ListingsFeedInitial();
}

class ListingsFeedLoading extends ListingsFeedState {
  const ListingsFeedLoading();
}

class ListingsFeedEmpty extends ListingsFeedState {
  final String? search;
  final String? category;
  final ListingCondition? condition;

  const ListingsFeedEmpty({
    this.search,
    this.category,
    this.condition,
  });

  @override
  List<Object?> get props => [search, category, condition];
}

class ListingsFeedLoaded extends ListingsFeedState {
  final List<ListingEntity> listings;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final String? search;
  final String? category;
  final ListingCondition? condition;

  const ListingsFeedLoaded({
    required this.listings,
    required this.currentPage,
    required this.lastPage,
    this.isLoadingMore = false,
    this.search,
    this.category,
    this.condition,
  });

  bool get hasMore => currentPage < lastPage;

  ListingsFeedLoaded copyWith({
    List<ListingEntity>? listings,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? search,
    String? category,
    ListingCondition? condition,
  }) {
    return ListingsFeedLoaded(
      listings: listings ?? this.listings,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      category: category ?? this.category,
      condition: condition ?? this.condition,
    );
  }

  @override
  List<Object?> get props => [
        listings,
        currentPage,
        lastPage,
        isLoadingMore,
        search,
        category,
        condition,
      ];
}

class ListingsFeedError extends ListingsFeedState {
  final String message;

  const ListingsFeedError(this.message);

  @override
  List<Object?> get props => [message];
}
