import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final int id;
  final String uuid;
  final String slug;
  final String sku;
  final String? barcode;
  final String name;
  final String nameEn;
  final String nameAr;
  final String? description;
  final int basePricePiastres;
  final int? salePricePiastres;
  final int effectivePricePiastres;
  final int? discountPercent;
  final String currency;
  final String? primaryImageUrl;
  final String stockStatus;
  final int availableStock;
  final bool isFeatured;
  final bool isCaveOriginal;
  final String? brandName;
  final String? categoryName;
  final List<String> images;
  final List<ProductSpecificationEntity> specifications;

  const ProductEntity({
    required this.id,
    required this.uuid,
    required this.slug,
    required this.sku,
    this.barcode,
    required this.name,
    required this.nameEn,
    required this.nameAr,
    this.description,
    required this.basePricePiastres,
    this.salePricePiastres,
    required this.effectivePricePiastres,
    this.discountPercent,
    this.currency = 'EGP',
    this.primaryImageUrl,
    this.stockStatus = 'in_stock',
    this.availableStock = 0,
    this.isFeatured = false,
    this.isCaveOriginal = false,
    this.brandName,
    this.categoryName,
    this.images = const [],
    this.specifications = const [],
  });

  /// Price in full EGP units formatted
  double get priceInEgp => effectivePricePiastres / 100.0;
  double get basePriceInEgp => basePricePiastres / 100.0;
  bool get hasDiscount => salePricePiastres != null && salePricePiastres! < basePricePiastres;

  @override
  List<Object?> get props => [
        id,
        uuid,
        slug,
        sku,
        name,
        effectivePricePiastres,
        stockStatus,
        isFeatured,
        isCaveOriginal,
      ];
}

class ProductSpecificationEntity extends Equatable {
  final String key;
  final String value;
  final String? unit;
  final bool isFilterable;

  const ProductSpecificationEntity({
    required this.key,
    required this.value,
    this.unit,
    this.isFilterable = true,
  });

  String get displayValue => unit != null ? '$value $unit' : value;

  @override
  List<Object?> get props => [key, value, unit, isFilterable];
}
