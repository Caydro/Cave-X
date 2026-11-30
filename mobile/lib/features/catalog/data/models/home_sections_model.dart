import '../../domain/entities/home_sections_entity.dart';
import 'category_model.dart';
import 'product_model.dart';

class HomeSectionsModel extends HomeSectionsEntity {
  const HomeSectionsModel({
    required super.serverTime,
    required super.flashDeals,
    required super.categories,
    required super.topSellers,
    required super.caveOriginals,
  });

  factory HomeSectionsModel.fromJson(Map<String, dynamic> json) {
    return HomeSectionsModel(
      serverTime: json['server_time'] as String? ?? DateTime.now().toIso8601String(),
      flashDeals: (json['flash_deals'] as List<dynamic>?)
              ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      topSellers: (json['top_sellers'] as List<dynamic>?)
              ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      caveOriginals: (json['cave_originals'] as List<dynamic>?)
              ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
