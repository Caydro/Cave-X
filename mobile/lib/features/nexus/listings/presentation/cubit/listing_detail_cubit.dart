import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

abstract class ListingDetailState extends Equatable {
  const ListingDetailState();

  @override
  List<Object?> get props => [];
}

class ListingDetailInitial extends ListingDetailState {
  const ListingDetailInitial();
}

class ListingDetailLoading extends ListingDetailState {
  const ListingDetailLoading();
}

class ListingDetailLoaded extends ListingDetailState {
  final ListingEntity listing;

  const ListingDetailLoaded(this.listing);

  @override
  List<Object?> get props => [listing];
}

class ListingDetailError extends ListingDetailState {
  final String message;

  const ListingDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class ListingDetailCubit extends Cubit<ListingDetailState> {
  final ListingsRepository repository;

  ListingDetailCubit({required this.repository})
      : super(const ListingDetailInitial());

  Future<void> fetchDetail(int id) async {
    emit(const ListingDetailLoading());
    try {
      final listing = await repository.getListingDetail(id);
      emit(ListingDetailLoaded(listing));
    } on NetworkException catch (e) {
      emit(ListingDetailError(e.message));
    } on ServerException catch (e) {
      emit(ListingDetailError(e.message));
    } catch (e) {
      emit(ListingDetailError(e.toString()));
    }
  }
}
