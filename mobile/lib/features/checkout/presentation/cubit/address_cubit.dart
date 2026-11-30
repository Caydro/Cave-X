import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/repositories/checkout_repository.dart';

abstract class AddressState extends Equatable {
  const AddressState();
  @override
  List<Object?> get props => [];
}

class AddressInitial extends AddressState {}

class AddressLoading extends AddressState {}

class AddressLoaded extends AddressState {
  final List<AddressEntity> addresses;
  final String? successMessage;

  const AddressLoaded({
    required this.addresses,
    this.successMessage,
  });

  AddressEntity? get defaultAddress {
    try {
      return addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return addresses.isNotEmpty ? addresses.first : null;
    }
  }

  @override
  List<Object?> get props => [addresses, successMessage];
}

class AddressError extends AddressState {
  final String message;
  const AddressError(this.message);

  @override
  List<Object?> get props => [message];
}

class AddressCubit extends Cubit<AddressState> {
  final CheckoutRepository repository;

  AddressCubit({required this.repository}) : super(AddressInitial());

  @override
  void emit(AddressState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> fetchAddresses() async {
    emit(AddressLoading());
    try {
      final list = await repository.getAddresses();
      emit(AddressLoaded(addresses: list));
    } on ServerException catch (e) {
      emit(AddressError(e.message));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> addAddress({
    required String recipientName,
    required String phone,
    required String streetAddress,
    String? buildingNo,
    String? floorNo,
    String? apartmentNo,
    required String city,
    required String stateGovernorate,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    emit(AddressLoading());
    try {
      await repository.saveAddress(
        recipientName: recipientName,
        phone: phone,
        streetAddress: streetAddress,
        buildingNo: buildingNo,
        floorNo: floorNo,
        apartmentNo: apartmentNo,
        city: city,
        stateGovernorate: stateGovernorate,
        postalCode: postalCode,
        latitude: latitude,
        longitude: longitude,
        isDefault: isDefault,
      );
      final updatedList = await repository.getAddresses();
      emit(AddressLoaded(addresses: updatedList, successMessage: 'Address saved successfully.'));
    } on ServerException catch (e) {
      emit(AddressError(e.message));
      await _reloadFallback();
    } catch (e) {
      emit(AddressError(e.toString()));
      await _reloadFallback();
    }
  }

  Future<void> updateAddress({
    required int addressId,
    required String recipientName,
    required String phone,
    required String streetAddress,
    String? buildingNo,
    String? floorNo,
    String? apartmentNo,
    required String city,
    required String stateGovernorate,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) async {
    emit(AddressLoading());
    try {
      await repository.updateAddress(
        addressId: addressId,
        recipientName: recipientName,
        phone: phone,
        streetAddress: streetAddress,
        buildingNo: buildingNo,
        floorNo: floorNo,
        apartmentNo: apartmentNo,
        city: city,
        stateGovernorate: stateGovernorate,
        postalCode: postalCode,
        latitude: latitude,
        longitude: longitude,
        isDefault: isDefault,
      );
      final updatedList = await repository.getAddresses();
      emit(AddressLoaded(addresses: updatedList, successMessage: 'Address updated successfully.'));
    } on ServerException catch (e) {
      emit(AddressError(e.message));
      await _reloadFallback();
    } catch (e) {
      emit(AddressError(e.toString()));
      await _reloadFallback();
    }
  }

  Future<void> setDefaultAddress(int addressId) async {
    try {
      await repository.setDefaultAddress(addressId);
      final updatedList = await repository.getAddresses();
      emit(AddressLoaded(addresses: updatedList, successMessage: 'Default delivery address updated.'));
    } on ServerException catch (e) {
      emit(AddressError(e.message));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> deleteAddress(int addressId) async {
    try {
      await repository.deleteAddress(addressId);
      final updatedList = await repository.getAddresses();
      emit(AddressLoaded(addresses: updatedList, successMessage: 'Address removed.'));
    } on ServerException catch (e) {
      emit(AddressError(e.message));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> _reloadFallback() async {
    try {
      final list = await repository.getAddresses();
      emit(AddressLoaded(addresses: list));
    } catch (_) {}
  }
}
