import '../../domain/entities/order_entity.dart';
import 'address_model.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.productId,
    super.variantId,
    required super.productName,
    required super.sku,
    super.imageUrl,
    required super.unitPricePiastres,
    required super.quantity,
    required super.totalPiastres,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as int? ?? 0,
      variantId: json['variant_id'] as int?,
      productName: json['snapshot_product_name'] as String? ?? json['product_name'] as String? ?? '',
      sku: json['snapshot_sku'] as String? ?? json['sku'] as String? ?? '',
      imageUrl: json['snapshot_image_url'] as String? ?? json['image_url'] as String?,
      unitPricePiastres: json['unit_price_piastres'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 1,
      totalPiastres: json['total_piastres'] as int? ?? 0,
    );
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.uuid,
    required super.orderNumber,
    required super.status,
    required super.paymentStatus,
    required super.deliveryMethod,
    required super.subtotalPiastres,
    required super.taxPiastres,
    required super.shippingFeePiastres,
    required super.discountPiastres,
    required super.totalPiastres,
    required super.currency,
    super.notes,
    super.paidAt,
    required super.createdAt,
    super.address,
    super.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems
        .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return OrderModel(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid'] as String? ?? '',
      orderNumber: json['order_number'] as String? ?? '',
      status: json['status'] as String? ?? 'pending_payment',
      paymentStatus: json['payment_status'] as String? ?? 'unpaid',
      deliveryMethod: json['delivery_method'] as String? ?? 'standard',
      subtotalPiastres: json['subtotal_piastres'] as int? ?? 0,
      taxPiastres: json['tax_piastres'] as int? ?? 0,
      shippingFeePiastres: json['shipping_fee_piastres'] as int? ?? 0,
      discountPiastres: json['discount_piastres'] as int? ?? 0,
      totalPiastres: json['total_piastres'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'EGP',
      notes: json['notes'] as String?,
      paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at'] as String) : null,
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'] as String) ?? DateTime.now())
          : DateTime.now(),
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      items: items,
    );
  }
}
