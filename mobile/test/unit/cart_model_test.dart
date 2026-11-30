import 'package:cave_x/features/cart/data/models/cart_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartModel & CartItemModel Tests', () {
    final tJson = {
      'cart_id': 5,
      'cart_uuid': 'cart-test-uuid',
      'currency': 'EGP',
      'tax_rate_percent': 14,
      'subtotal_piastres': 6000000,
      'discount_piastres': 500000,
      'tax_piastres': 770000,
      'shipping_fee_piastres': 0,
      'total_piastres': 6270000,
      'items_count': 2,
      'free_shipping_threshold_piastres': 100000,
      'items': [
        {
          'id': 1,
          'product_id': 101,
          'variant_id': null,
          'name_en': 'RTX 4080 Super',
          'name_ar': '4080 سوبر',
          'brand_name': 'ASUS',
          'slug': 'asus-rtx-4080-super',
          'sku': 'GPU-4080S',
          'primary_image_url': 'https://example.com/gpu.png',
          'unit_price_piastres': 6000000,
          'original_price_piastres': 6500000,
          'quantity': 1,
          'total_price_piastres': 6000000,
          'available_stock': 4,
          'is_in_stock': true,
        }
      ]
    };

    test('should parse correctly from API json response', () {
      final cart = CartModel.fromJson(tJson);

      expect(cart.cartId, 5);
      expect(cart.cartUuid, 'cart-test-uuid');
      expect(cart.subtotalPiastres, 6000000);
      expect(cart.subtotalInEgp, 60000.0);
      expect(cart.discountInEgp, 5000.0);
      expect(cart.taxInEgp, 7700.0);
      expect(cart.totalInEgp, 62700.0);
      expect(cart.isFreeShipping, true);
      expect(cart.freeShippingProgress, 1.0);
      expect(cart.freeShippingRemainingInEgp, 0.0);
      expect(cart.items.length, 1);

      final item = cart.items.first;
      expect(item.nameEn, 'RTX 4080 Super');
      expect(item.unitPriceInEgp, 60000.0);
      expect(item.originalPriceInEgp, 65000.0);
      expect(item.hasDiscount, true);
      expect(item.isInStock, true);
    });

    test('should calculate remaining free shipping when under threshold', () {
      final underThresholdJson = Map<String, dynamic>.from(tJson);
      underThresholdJson['subtotal_piastres'] = 40000; // 400 EGP out of 1000 EGP
      underThresholdJson['shipping_fee_piastres'] = 5000;

      final cart = CartModel.fromJson(underThresholdJson);
      expect(cart.isFreeShipping, false);
      expect(cart.freeShippingRemainingInEgp, 600.0); // (100000 - 40000) / 100
      expect(cart.freeShippingProgress, 0.4);
    });
  });
}
