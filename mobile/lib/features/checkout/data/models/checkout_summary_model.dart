import 'package:cave_x/features/cart/data/models/cart_model.dart';
import '../../domain/entities/checkout_summary_entity.dart';
import 'address_model.dart';

class DeliveryMethodModel extends DeliveryMethodEntity {
  const DeliveryMethodModel({
    required super.id,
    required super.nameEn,
    required super.nameAr,
    required super.estDelivery,
  });

  factory DeliveryMethodModel.fromJson(Map<String, dynamic> json) {
    return DeliveryMethodModel(
      id: json['id'] as String? ?? 'standard',
      nameEn: json['name_en'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      estDelivery: json['est_delivery'] as String? ?? '',
    );
  }
}

class PaymentMethodModel extends PaymentMethodEntity {
  const PaymentMethodModel({
    required super.id,
    required super.nameEn,
    required super.nameAr,
    required super.gateway,
    required super.icon,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String? ?? 'cod',
      nameEn: json['name_en'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      gateway: json['gateway'] as String? ?? 'cod',
      icon: json['icon'] as String? ?? 'payments',
    );
  }
}

class CheckoutSummaryModel extends CheckoutSummaryEntity {
  const CheckoutSummaryModel({
    super.cart,
    required super.addresses,
    super.defaultAddress,
    required super.deliveryMethods,
    required super.paymentMethods,
  });

  factory CheckoutSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawAddresses = json['addresses'] as List<dynamic>? ?? [];
    final addresses = rawAddresses
        .map((a) => AddressModel.fromJson(a as Map<String, dynamic>))
        .toList();

    final rawDelivery = json['delivery_methods'] as List<dynamic>? ?? [];
    final deliveryMethods = rawDelivery
        .map((d) => DeliveryMethodModel.fromJson(d as Map<String, dynamic>))
        .toList();

    final rawPayment = json['payment_methods'] as List<dynamic>? ?? [];
    final paymentMethods = rawPayment
        .map((p) => PaymentMethodModel.fromJson(p as Map<String, dynamic>))
        .toList();

    final cart = json['cart'] != null
        ? CartModel.fromJson(json['cart'] as Map<String, dynamic>)
        : null;

    final defaultAddress = json['default_address'] != null
        ? AddressModel.fromJson(json['default_address'] as Map<String, dynamic>)
        : (addresses.isNotEmpty ? addresses.first : null);

    return CheckoutSummaryModel(
      cart: cart,
      addresses: addresses,
      defaultAddress: defaultAddress,
      deliveryMethods: deliveryMethods,
      paymentMethods: paymentMethods,
    );
  }
}
