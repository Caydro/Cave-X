import '../../domain/entities/builder_component_entity.dart';

class BuilderComponentModel extends BuilderComponentEntity {
  const BuilderComponentModel({
    required super.id,
    required super.uuid,
    required super.slug,
    required super.sku,
    required super.nameEn,
    required super.nameAr,
    required super.basePricePiastres,
    super.salePricePiastres,
    required super.isInStock,
    super.primaryImage,
    super.brandName,
    required super.categoryName,
    required super.attributes,
  });

  factory BuilderComponentModel.fromJson(Map<String, dynamic> json) {
    return BuilderComponentModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      basePricePiastres: json['base_price_piastres'] as int? ?? 0,
      salePricePiastres: json['sale_price_piastres'] as int?,
      isInStock: json['is_in_stock'] == true || json['is_in_stock'] == 1,
      primaryImage: json['primary_image'] as String?,
      brandName: json['brand'] != null ? (json['brand'] as Map)['name'] as String? : null,
      categoryName: json['category'] != null
          ? ((json['category'] as Map)['name_en'] as String? ?? '')
          : '',
      attributes: (json['attributes'] as Map<String, dynamic>?) ?? {},
    );
  }
}
