import 'package:equatable/equatable.dart';
import 'cart_item_entity.dart';

class CartEntity extends Equatable {
  final int cartId;
  final String cartUuid;
  final String currency;
  final int taxRatePercent;
  final int subtotalPiastres;
  final int discountPiastres;
  final int taxPiastres;
  final int shippingFeePiastres;
  final int totalPiastres;
  final int itemsCount;
  final int freeShippingThresholdPiastres;
  final List<CartItemEntity> items;

  const CartEntity({
    required this.cartId,
    required this.cartUuid,
    required this.currency,
    required this.taxRatePercent,
    required this.subtotalPiastres,
    required this.discountPiastres,
    required this.taxPiastres,
    required this.shippingFeePiastres,
    required this.totalPiastres,
    required this.itemsCount,
    required this.freeShippingThresholdPiastres,
    required this.items,
  });

  double get subtotalInEgp => subtotalPiastres / 100.0;
  double get discountInEgp => discountPiastres / 100.0;
  double get taxInEgp => taxPiastres / 100.0;
  double get shippingFeeInEgp => shippingFeePiastres / 100.0;
  double get totalInEgp => totalPiastres / 100.0;
  bool get isFreeShipping => shippingFeePiastres == 0 && itemsCount > 0;
  bool get isEmpty => items.isEmpty;

  double get freeShippingRemainingInEgp {
    final remaining = freeShippingThresholdPiastres - subtotalPiastres;
    return remaining > 0 ? remaining / 100.0 : 0.0;
  }

  double get freeShippingProgress {
    if (freeShippingThresholdPiastres <= 0) return 1.0;
    return (subtotalPiastres / freeShippingThresholdPiastres).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        cartId,
        cartUuid,
        currency,
        taxRatePercent,
        subtotalPiastres,
        discountPiastres,
        taxPiastres,
        shippingFeePiastres,
        totalPiastres,
        itemsCount,
        freeShippingThresholdPiastres,
        items,
      ];
}
