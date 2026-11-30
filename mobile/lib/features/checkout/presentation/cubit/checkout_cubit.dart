import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/repositories/checkout_repository.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final CheckoutRepository repository;

  CheckoutCubit({required this.repository}) : super(const CheckoutInitial());

  @override
  void emit(CheckoutState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> loadCheckoutSummary() async {
    emit(const CheckoutLoading());
    try {
      final summary = await repository.getCheckoutSummary();
      final defaultAddr = summary.defaultAddress ??
          (summary.addresses.isNotEmpty ? summary.addresses.first : null);

      emit(CheckoutSummaryLoaded(
        summary: summary,
        selectedAddress: defaultAddr,
        selectedDeliveryMethod: 'standard',
        selectedPaymentMethod: 'cod',
      ));
    } on ServerException catch (e) {
      emit(CheckoutError(message: e.message));
    } on NetworkException catch (e) {
      emit(CheckoutError(message: e.message));
    } catch (e) {
      emit(const CheckoutError(message: 'Failed to prepare checkout. Please try again.'));
    }
  }

  void selectAddress(AddressEntity address) {
    if (state is CheckoutSummaryLoaded) {
      final current = state as CheckoutSummaryLoaded;
      emit(current.copyWith(selectedAddress: address));
    }
  }

  void selectDeliveryMethod(String method) {
    if (state is CheckoutSummaryLoaded) {
      final current = state as CheckoutSummaryLoaded;
      emit(current.copyWith(selectedDeliveryMethod: method));
    }
  }

  void selectPaymentMethod(String method) {
    if (state is CheckoutSummaryLoaded) {
      final current = state as CheckoutSummaryLoaded;
      emit(current.copyWith(selectedPaymentMethod: method));
    }
  }

  void setNotes(String notes) {
    if (state is CheckoutSummaryLoaded) {
      final current = state as CheckoutSummaryLoaded;
      emit(current.copyWith(notes: notes));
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
    try {
      final newAddress = await repository.saveAddress(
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

      await loadCheckoutSummary();
      selectAddress(newAddress);
    } on ServerException catch (e) {
      if (state is CheckoutSummaryLoaded) {
        emit((state as CheckoutSummaryLoaded).copyWith(errorMessage: e.message));
      }
    } catch (_) {
      if (state is CheckoutSummaryLoaded) {
        emit((state as CheckoutSummaryLoaded).copyWith(errorMessage: 'Failed to save address.'));
      }
    }
  }

  Future<void> placeOrder({Map<String, dynamic>? paymentPayload}) async {
    if (state is! CheckoutSummaryLoaded) return;
    final current = state as CheckoutSummaryLoaded;

    if (current.selectedAddress == null) {
      emit(current.copyWith(errorMessage: 'Please select a delivery address.'));
      return;
    }

    emit(current.copyWith(isSubmitting: true, errorMessage: null));

    final idempotencyKey = 'idemp_${DateTime.now().millisecondsSinceEpoch}_${current.selectedAddress!.id}';

    try {
      final order = await repository.processCheckout(
        addressId: current.selectedAddress!.id,
        deliveryMethod: current.selectedDeliveryMethod,
        paymentMethod: current.selectedPaymentMethod,
        notes: current.notes,
        paymentPayload: paymentPayload,
        idempotencyKey: idempotencyKey,
      );

      emit(CheckoutSuccess(order: order));
    } on ServerException catch (e) {
      emit(current.copyWith(isSubmitting: false, errorMessage: e.message));
    } on NetworkException catch (e) {
      emit(current.copyWith(isSubmitting: false, errorMessage: e.message));
    } catch (e) {
      emit(current.copyWith(
        isSubmitting: false,
        errorMessage: 'Checkout processing failed. Please check your network and try again.',
      ));
    }
  }
}
