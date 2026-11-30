import 'package:equatable/equatable.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/entities/checkout_summary_entity.dart';
import '../../domain/entities/order_entity.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

class CheckoutSummaryLoaded extends CheckoutState {
  final CheckoutSummaryEntity summary;
  final AddressEntity? selectedAddress;
  final String selectedDeliveryMethod;
  final String selectedPaymentMethod;
  final String? notes;
  final bool isSubmitting;
  final String? errorMessage;

  const CheckoutSummaryLoaded({
    required this.summary,
    this.selectedAddress,
    this.selectedDeliveryMethod = 'standard',
    this.selectedPaymentMethod = 'cod',
    this.notes,
    this.isSubmitting = false,
    this.errorMessage,
  });

  CheckoutSummaryLoaded copyWith({
    CheckoutSummaryEntity? summary,
    AddressEntity? selectedAddress,
    String? selectedDeliveryMethod,
    String? selectedPaymentMethod,
    String? notes,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return CheckoutSummaryLoaded(
      summary: summary ?? this.summary,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      selectedDeliveryMethod: selectedDeliveryMethod ?? this.selectedDeliveryMethod,
      selectedPaymentMethod: selectedPaymentMethod ?? this.selectedPaymentMethod,
      notes: notes ?? this.notes,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        summary,
        selectedAddress,
        selectedDeliveryMethod,
        selectedPaymentMethod,
        notes,
        isSubmitting,
        errorMessage,
      ];
}

class CheckoutSuccess extends CheckoutState {
  final OrderEntity order;

  const CheckoutSuccess({required this.order});

  @override
  List<Object?> get props => [order];
}

class CheckoutError extends CheckoutState {
  final String message;

  const CheckoutError({required this.message});

  @override
  List<Object?> get props => [message];
}
