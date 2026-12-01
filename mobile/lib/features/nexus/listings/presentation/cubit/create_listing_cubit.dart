import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

abstract class CreateListingState extends Equatable {
  const CreateListingState();

  @override
  List<Object?> get props => [];
}

class CreateListingInitial extends CreateListingState {
  const CreateListingInitial();
}

class CreateListingSubmitting extends CreateListingState {
  const CreateListingSubmitting();
}

class CreateListingSuccess extends CreateListingState {
  final ListingEntity listing;

  const CreateListingSuccess(this.listing);

  @override
  List<Object?> get props => [listing];
}

class CreateListingError extends CreateListingState {
  final String message;

  const CreateListingError(this.message);

  @override
  List<Object?> get props => [message];
}

class CreateListingCubit extends Cubit<CreateListingState> {
  final ListingsRepository repository;

  CreateListingCubit({required this.repository})
      : super(const CreateListingInitial());

  Future<String?> uploadImage(String filePath) async {
    try {
      final url = await repository.uploadListingImage(filePath);
      return url.isNotEmpty ? url : null;
    } on NetworkException catch (e) {
      if (!isClosed) emit(CreateListingError(e.message));
      return null;
    } on ServerException catch (e) {
      if (!isClosed) emit(CreateListingError(e.message));
      return null;
    } catch (e) {
      if (!isClosed) emit(CreateListingError('Failed to upload image: $e'));
      return null;
    }
  }

  Future<void> submitListing({
    required String title,
    required String description,
    required double price,
    required String category,
    required ListingCondition condition,
    List<String> images = const [],
    String? location,
    bool isNegotiable = true,
  }) async {
    emit(const CreateListingSubmitting());
    try {
      final listing = await repository.createListing(
        title: title,
        description: description,
        price: price,
        category: category,
        condition: condition,
        images: images,
        location: location,
        isNegotiable: isNegotiable,
      );
      emit(CreateListingSuccess(listing));
    } on NetworkException catch (e) {
      emit(CreateListingError(e.message));
    } on ServerException catch (e) {
      emit(CreateListingError(e.message));
    } catch (e) {
      emit(CreateListingError(e.toString()));
    }
  }

  void reset() => emit(const CreateListingInitial());
}
