import 'package:equatable/equatable.dart';
import 'address_entity.dart';

class OrderItemEntity extends Equatable {
  final int id;
  final int productId;
  final int? variantId;
  final String productName;
  final String sku;
  final String? imageUrl;
  final int unitPricePiastres;
  final int quantity;
  final int totalPiastres;

  const OrderItemEntity({
    required this.id,
    required this.productId,
    this.variantId,
    required this.productName,
    required this.sku,
    this.imageUrl,
    required this.unitPricePiastres,
    required this.quantity,
    required this.totalPiastres,
  });

  double get unitPriceInEgp => unitPricePiastres / 100.0;
  double get totalPriceInEgp => totalPiastres / 100.0;

  @override
  List<Object?> get props => [
        id,
        productId,
        variantId,
        productName,
        sku,
        imageUrl,
        unitPricePiastres,
        quantity,
        totalPiastres,
      ];
}

class OrderEntity extends Equatable {
  final int id;
  final String uuid;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String deliveryMethod;
  final int subtotalPiastres;
  final int taxPiastres;
  final int shippingFeePiastres;
  final int discountPiastres;
  final int totalPiastres;
  final String currency;
  final String? notes;
  final DateTime? paidAt;
  final DateTime createdAt;
  final AddressEntity? address;
  final List<OrderItemEntity> items;

  const OrderEntity({
    required this.id,
    required this.uuid,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.deliveryMethod,
    required this.subtotalPiastres,
    required this.taxPiastres,
    required this.shippingFeePiastres,
    required this.discountPiastres,
    required this.totalPiastres,
    required this.currency,
    this.notes,
    this.paidAt,
    required this.createdAt,
    this.address,
    this.items = const [],
  });

  double get totalInEgp => totalPiastres / 100.0;
  double get subtotalInEgp => subtotalPiastres / 100.0;
  double get shippingFeeInEgp => shippingFeePiastres / 100.0;
  double get taxInEgp => taxPiastres / 100.0;
  double get discountInEgp => discountPiastres / 100.0;

  @override
  List<Object?> get props => [
        id,
        uuid,
        orderNumber,
        status,
        paymentStatus,
        deliveryMethod,
        subtotalPiastres,
        taxPiastres,
        shippingFeePiastres,
        discountPiastres,
        totalPiastres,
        currency,
        notes,
        paidAt,
        createdAt,
        address,
        items,
      ];
}
