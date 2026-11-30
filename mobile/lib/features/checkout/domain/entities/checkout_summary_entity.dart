import 'package:cave_x/features/cart/domain/entities/cart_entity.dart';
import 'package:equatable/equatable.dart';
import 'address_entity.dart';

class DeliveryMethodEntity extends Equatable {
  final String id;
  final String nameEn;
  final String nameAr;
  final String estDelivery;

  const DeliveryMethodEntity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.estDelivery,
  });

  @override
  List<Object?> get props => [id, nameEn, nameAr, estDelivery];
}

class PaymentMethodEntity extends Equatable {
  final String id;
  final String nameEn;
  final String nameAr;
  final String gateway;
  final String icon;

  const PaymentMethodEntity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.gateway,
    required this.icon,
  });

  @override
  List<Object?> get props => [id, nameEn, nameAr, gateway, icon];
}

class CheckoutSummaryEntity extends Equatable {
  final CartEntity? cart;
  final List<AddressEntity> addresses;
  final AddressEntity? defaultAddress;
  final List<DeliveryMethodEntity> deliveryMethods;
  final List<PaymentMethodEntity> paymentMethods;

  const CheckoutSummaryEntity({
    this.cart,
    required this.addresses,
    this.defaultAddress,
    required this.deliveryMethods,
    required this.paymentMethods,
  });

  @override
  List<Object?> get props => [
        cart,
        addresses,
        defaultAddress,
        deliveryMethods,
        paymentMethods,
      ];
}
