import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchSuggestionsLoaded extends SearchState {
  final List<ProductEntity> suggestions;

  const SearchSuggestionsLoaded(this.suggestions);

  @override
  List<Object?> get props => [suggestions];
}

class SearchResultsLoaded extends SearchState {
  final String query;
  final List<ProductEntity> results;
  final int total;

  const SearchResultsLoaded({
    required this.query,
    required this.results,
    required this.total,
  });

  @override
  List<Object?> get props => [query, results, total];
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object?> get props => [message];
}
