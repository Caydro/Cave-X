import '../../domain/entities/cart_item_entity.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.productId,
    super.variantId,
    required super.nameEn,
    required super.nameAr,
    super.brandName,
    required super.slug,
    required super.sku,
    super.primaryImageUrl,
    required super.unitPricePiastres,
    required super.originalPricePiastres,
    required super.quantity,
    required super.totalPricePiastres,
    required super.availableStock,
    required super.isInStock,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as int? ?? 0,
      variantId: json['variant_id'] as int?,
      nameEn: json['name_en'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      brandName: json['brand_name'] as String?,
      slug: json['slug'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      primaryImageUrl: json['primary_image_url'] as String?,
      unitPricePiastres: json['unit_price_piastres'] as int? ?? 0,
      originalPricePiastres: json['original_price_piastres'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 1,
      totalPricePiastres: json['total_price_piastres'] as int? ?? 0,
      availableStock: json['available_stock'] as int? ?? 0,
      isInStock: json['is_in_stock'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'variant_id': variantId,
      'name_en': nameEn,
      'name_ar': nameAr,
      'brand_name': brandName,
      'slug': slug,
      'sku': sku,
      'primary_image_url': primaryImageUrl,
      'unit_price_piastres': unitPricePiastres,
      'original_price_piastres': originalPricePiastres,
      'quantity': quantity,
      'total_price_piastres': totalPricePiastres,
      'available_stock': availableStock,
      'is_in_stock': isInStock,
    };
  }
}
