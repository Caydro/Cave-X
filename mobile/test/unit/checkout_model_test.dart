import 'package:cave_x/features/checkout/data/models/address_model.dart';
import 'package:cave_x/features/checkout/data/models/checkout_summary_model.dart';
import 'package:cave_x/features/checkout/data/models/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Checkout Models Tests', () {
    test('AddressModel parses correctly and formats full Egyptian address', () {
      final json = {
        'id': 10,
        'uuid': 'addr-uuid-1',
        'recipient_name': 'Hassan Zaki',
        'phone': '+201012345678',
        'street_address': '90 South St, 5th Settlement',
        'building_no': '15',
        'floor_no': '2',
        'apartment_no': '6',
        'city': 'New Cairo',
        'state_governorate': 'Cairo',
        'postal_code': '11835',
        'is_default': 1,
      };

      final address = AddressModel.fromJson(json);

      expect(address.id, 10);
      expect(address.recipientName, 'Hassan Zaki');
      expect(address.isDefault, true);
      expect(address.formattedAddress, contains('90 South St, 5th Settlement'));
      expect(address.formattedAddress, contains('Bldg 15'));
      expect(address.formattedAddress, contains('Apt 6'));
      expect(address.formattedAddress, contains('New Cairo, Cairo'));
    });

    test('OrderModel parses correctly with integer Piastres currency arithmetic', () {
      final json = {
        'id': 100,
        'uuid': 'order-uuid-99',
        'order_number': 'CVX-20261130-9988',
        'status': 'confirmed',
        'payment_status': 'captured',
        'delivery_method': 'express',
        'subtotal_piastres': 5000000,
        'tax_piastres': 700000,
        'shipping_fee_piastres': 0,
        'discount_piastres': 0,
        'total_piastres': 5700000,
        'currency': 'EGP',
        'paid_at': '2026-11-30T18:00:00Z',
        'created_at': '2026-11-30T17:55:00Z',
        'items': [
          {
            'id': 1,
            'product_id': 5,
            'snapshot_product_name': 'RTX 4080 Super',
            'snapshot_sku': 'GPU-4080S',
            'unit_price_piastres': 5000000,
            'quantity': 1,
            'total_piastres': 5000000,
          }
        ]
      };

      final order = OrderModel.fromJson(json);

      expect(order.orderNumber, 'CVX-20261130-9988');
      expect(order.subtotalInEgp, 50000.0);
      expect(order.taxInEgp, 7000.0);
      expect(order.totalInEgp, 57000.0);
      expect(order.items.length, 1);
      expect(order.items.first.productName, 'RTX 4080 Super');
      expect(order.items.first.totalPriceInEgp, 50000.0);
    });

    test('CheckoutSummaryModel parses payment and delivery methods', () {
      final json = {
        'addresses': [
          {
            'id': 1,
            'uuid': 'uuid-1',
            'recipient_name': 'Ali',
            'phone': '+2010',
            'street_address': 'St',
            'city': 'Cairo',
            'state_governorate': 'Cairo',
            'is_default': true,
          }
        ],
        'default_address': {
          'id': 1,
          'uuid': 'uuid-1',
          'recipient_name': 'Ali',
          'phone': '+2010',
          'street_address': 'St',
          'city': 'Cairo',
          'state_governorate': 'Cairo',
          'is_default': true,
        },
        'delivery_methods': [
          {
            'id': 'standard',
            'name_en': 'Standard Courier',
            'name_ar': 'شحن قياسي',
            'est_delivery': '2-3 Days',
          }
        ],
        'payment_methods': [
          {
            'id': 'card',
            'name_en': 'Credit Card',
            'name_ar': 'بطاقة بنكية',
            'gateway': 'paymob',
            'icon': 'credit_card',
          },
          {
            'id': 'cod',
            'name_en': 'Cash on Delivery',
            'name_ar': 'الدفع عند الاستلام',
            'gateway': 'cod',
            'icon': 'payments',
          }
        ],
      };

      final summary = CheckoutSummaryModel.fromJson(json);

      expect(summary.addresses.length, 1);
      expect(summary.defaultAddress?.recipientName, 'Ali');
      expect(summary.deliveryMethods.length, 1);
      expect(summary.paymentMethods.length, 2);
      expect(summary.paymentMethods.any((p) => p.id == 'cod'), true);
      expect(summary.paymentMethods.any((p) => p.id == 'card'), true);
    });
  });
}
