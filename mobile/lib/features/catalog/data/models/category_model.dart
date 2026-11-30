import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.uuid,
    required super.slug,
    required super.name,
    required super.nameEn,
    required super.nameAr,
    super.iconUrl,
    super.bannerUrl,
    super.sortOrder,
    super.children,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String? ?? json['name_en'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      iconUrl: json['icon_url'] as String?,
      bannerUrl: json['banner_url'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      children: (json['children'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
