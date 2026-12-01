import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';
import 'listings_feed_state.dart';

class ListingsFeedCubit extends Cubit<ListingsFeedState> {
  final ListingsRepository repository;

  String? _search;
  String? _category;
  ListingCondition? _condition;

  ListingsFeedCubit({required this.repository})
      : super(const ListingsFeedInitial());

  String? get currentSearch => _search;
  String? get currentCategory => _category;
  ListingCondition? get currentCondition => _condition;

  Future<void> fetchListings({
    String? search,
    String? category,
    ListingCondition? condition,
    bool resetFilters = false,
  }) async {
    if (resetFilters) {
      _search = null;
      _category = null;
      _condition = null;
    } else {
      if (search != null) _search = search.trim().isEmpty ? null : search.trim();
      if (category != null) _category = category == 'All' ? null : category;
      if (condition != null) _condition = condition;
    }

    emit(const ListingsFeedLoading());
    try {
      final result = await repository.getListings(
        page: 1,
        search: _search,
        category: _category,
        condition: _condition,
      );

      if (result.items.isEmpty) {
        emit(ListingsFeedEmpty(
          search: _search,
          category: _category,
          condition: _condition,
        ));
      } else {
        emit(ListingsFeedLoaded(
          listings: result.items,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          search: _search,
          category: _category,
          condition: _condition,
        ));
      }
    } on NetworkException catch (e) {
      emit(ListingsFeedError(e.message));
    } on ServerException catch (e) {
      emit(ListingsFeedError(e.message));
    } catch (e) {
      emit(ListingsFeedError(e.toString()));
    }
  }

  Future<void> setConditionFilter(ListingCondition? condition) async {
    _condition = condition;
    await fetchListings();
  }

  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! ListingsFeedLoaded ||
        currentState.isLoadingMore ||
        !currentState.hasMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    try {
      final result = await repository.getListings(
        page: currentState.currentPage + 1,
        search: _search,
        category: _category,
        condition: _condition,
      );

      emit(currentState.copyWith(
        listings: [...currentState.listings, ...result.items],
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        isLoadingMore: false,
      ));
    } catch (_) {
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }
}
