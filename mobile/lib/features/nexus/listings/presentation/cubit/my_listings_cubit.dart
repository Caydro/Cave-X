import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

abstract class MyListingsState extends Equatable {
  const MyListingsState();

  @override
  List<Object?> get props => [];
}

class MyListingsInitial extends MyListingsState {
  const MyListingsInitial();
}

class MyListingsLoading extends MyListingsState {
  const MyListingsLoading();
}

class MyListingsEmpty extends MyListingsState {
  const MyListingsEmpty();
}

class MyListingsLoaded extends MyListingsState {
  final List<ListingEntity> listings;
  final int? deletingId;

  const MyListingsLoaded({
    required this.listings,
    this.deletingId,
  });

  @override
  List<Object?> get props => [listings, deletingId];
}

class MyListingsError extends MyListingsState {
  final String message;

  const MyListingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class MyListingsCubit extends Cubit<MyListingsState> {
  final ListingsRepository repository;

  MyListingsCubit({required this.repository})
      : super(const MyListingsInitial());

  Future<void> fetchMyListings() async {
    emit(const MyListingsLoading());
    try {
      final items = await repository.getMyListings();
      if (items.isEmpty) {
        emit(const MyListingsEmpty());
      } else {
        emit(MyListingsLoaded(listings: items));
      }
    } on NetworkException catch (e) {
      emit(MyListingsError(e.message));
    } on ServerException catch (e) {
      emit(MyListingsError(e.message));
    } catch (e) {
      emit(MyListingsError(e.toString()));
    }
  }

  Future<void> deleteListing(int id) async {
    final current = state;
    if (current is! MyListingsLoaded) return;

    emit(MyListingsLoaded(listings: current.listings, deletingId: id));
    try {
      await repository.deleteListing(id);
      final updated = current.listings.where((e) => e.id != id).toList();
      if (updated.isEmpty) {
        emit(const MyListingsEmpty());
      } else {
        emit(MyListingsLoaded(listings: updated));
      }
    } on NetworkException catch (e) {
      emit(MyListingsError(e.message));
    } on ServerException catch (e) {
      emit(MyListingsError(e.message));
    } catch (e) {
      emit(MyListingsError(e.toString()));
    }
  }
}
