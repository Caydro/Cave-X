import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.uuid,
    required super.slug,
    required super.sku,
    super.barcode,
    required super.name,
    required super.nameEn,
    required super.nameAr,
    super.description,
    required super.basePricePiastres,
    super.salePricePiastres,
    required super.effectivePricePiastres,
    super.discountPercent,
    super.currency,
    super.primaryImageUrl,
    super.stockStatus,
    super.availableStock,
    super.isFeatured,
    super.isCaveOriginal,
    super.brandName,
    super.categoryName,
    super.images,
    super.specifications,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Specs parsing
    final specsList = (json['specifications'] as List<dynamic>?)
            ?.map((e) {
              final map = e as Map<String, dynamic>;
              return ProductSpecificationEntity(
                key: map['key'] as String,
                value: map['value'].toString(),
                unit: map['unit'] as String?,
                isFilterable: map['is_filterable'] as bool? ?? true,
              );
            })
            .toList() ??
        const [];

    // Images parsing
    final imagesList = (json['images'] as List<dynamic>?)
            ?.map((e) {
              if (e is String) return e;
              if (e is Map<String, dynamic>) return e['url'] as String;
              return '';
            })
            .where((s) => s.isNotEmpty)
            .toList() ??
        const [];

    final brandMap = json['brand'] as Map<String, dynamic>?;
    final categoryMap = json['category'] as Map<String, dynamic>?;

    return ProductModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String,
      slug: json['slug'] as String,
      sku: json['sku'] as String,
      barcode: json['barcode'] as String?,
      name: json['name'] as String? ?? json['name_en'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      description: json['description'] as String? ?? json['description_en'] as String?,
      basePricePiastres: json['base_price_piastres'] as int,
      salePricePiastres: json['sale_price_piastres'] as int?,
      effectivePricePiastres: json['effective_price_piastres'] as int? ?? json['base_price_piastres'] as int,
      discountPercent: json['discount_percent'] as int?,
      currency: json['currency'] as String? ?? 'EGP',
      primaryImageUrl: json['primary_image_url'] as String?,
      stockStatus: json['stock_status'] as String? ?? 'in_stock',
      availableStock: json['available_stock'] as int? ?? 0,
      isFeatured: json['is_featured'] as bool? ?? false,
      isCaveOriginal: json['is_cave_original'] as bool? ?? false,
      brandName: brandMap?['name'] as String?,
      categoryName: categoryMap?['name'] as String?,
      images: imagesList,
      specifications: specsList,
    );
  }
}
