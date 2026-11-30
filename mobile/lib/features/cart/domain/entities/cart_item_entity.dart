import 'package:equatable/equatable.dart';

class CartItemEntity extends Equatable {
  final int id;
  final int productId;
  final int? variantId;
  final String nameEn;
  final String nameAr;
  final String? brandName;
  final String slug;
  final String sku;
  final String? primaryImageUrl;
  final int unitPricePiastres;
  final int originalPricePiastres;
  final int quantity;
  final int totalPricePiastres;
  final int availableStock;
  final bool isInStock;

  const CartItemEntity({
    required this.id,
    required this.productId,
    this.variantId,
    required this.nameEn,
    required this.nameAr,
    this.brandName,
    required this.slug,
    required this.sku,
    this.primaryImageUrl,
    required this.unitPricePiastres,
    required this.originalPricePiastres,
    required this.quantity,
    required this.totalPricePiastres,
    required this.availableStock,
    required this.isInStock,
  });

  double get unitPriceInEgp => unitPricePiastres / 100.0;
  double get originalPriceInEgp => originalPricePiastres / 100.0;
  double get totalPriceInEgp => totalPricePiastres / 100.0;
  bool get hasDiscount => originalPricePiastres > unitPricePiastres;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [
        id,
        productId,
        variantId,
        nameEn,
        nameAr,
        brandName,
        slug,
        sku,
        primaryImageUrl,
        unitPricePiastres,
        originalPricePiastres,
        quantity,
        totalPricePiastres,
        availableStock,
        isInStock,
      ];
}
