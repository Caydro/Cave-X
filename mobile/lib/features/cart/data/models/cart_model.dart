import '../../domain/entities/cart_entity.dart';
import 'cart_item_model.dart';

class CartModel extends CartEntity {
  const CartModel({
    required super.cartId,
    required super.cartUuid,
    required super.currency,
    required super.taxRatePercent,
    required super.subtotalPiastres,
    required super.discountPiastres,
    required super.taxPiastres,
    required super.shippingFeePiastres,
    required super.totalPiastres,
    required super.itemsCount,
    required super.freeShippingThresholdPiastres,
    required super.items,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems
        .map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return CartModel(
      cartId: json['cart_id'] as int? ?? 0,
      cartUuid: json['cart_uuid'] as String? ?? '',
      currency: json['currency'] as String? ?? 'EGP',
      taxRatePercent: json['tax_rate_percent'] as int? ?? 14,
      subtotalPiastres: json['subtotal_piastres'] as int? ?? 0,
      discountPiastres: json['discount_piastres'] as int? ?? 0,
      taxPiastres: json['tax_piastres'] as int? ?? 0,
      shippingFeePiastres: json['shipping_fee_piastres'] as int? ?? 0,
      totalPiastres: json['total_piastres'] as int? ?? 0,
      itemsCount: json['items_count'] as int? ?? 0,
      freeShippingThresholdPiastres: json['free_shipping_threshold_piastres'] as int? ?? 100000,
      items: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cart_id': cartId,
      'cart_uuid': cartUuid,
      'currency': currency,
      'tax_rate_percent': taxRatePercent,
      'subtotal_piastres': subtotalPiastres,
      'discount_piastres': discountPiastres,
      'tax_piastres': taxPiastres,
      'shipping_fee_piastres': shippingFeePiastres,
      'total_piastres': totalPiastres,
      'items_count': itemsCount,
      'free_shipping_threshold_piastres': freeShippingThresholdPiastres,
      'items': items
          .map((item) => item is CartItemModel ? item.toJson() : null)
          .where((item) => item != null)
          .toList(),
    };
  }
}
