import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final CatalogRepository repository;

  SearchCubit({required this.repository}) : super(SearchInitial());

  @override
  void emit(SearchState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> search(String query, {int page = 1}) async {
    if (query.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());
    try {
      final result = await repository.search(query, page: page);
      emit(SearchResultsLoaded(
        query: query,
        results: result.products,
        total: result.total,
      ));
    } on Failure catch (e) {
      emit(SearchError(e.message));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  Future<void> getSuggestions(String query) async {
    if (query.trim().length < 2) {
      emit(SearchInitial());
      return;
    }

    try {
      final suggestions = await repository.getSuggestions(query);
      emit(SearchSuggestionsLoaded(suggestions));
    } catch (_) {
      // Keep suggestions failure silent
    }
  }

  void clearSearch() {
    emit(SearchInitial());
  }
}
