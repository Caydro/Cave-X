import 'package:equatable/equatable.dart';
import 'category_entity.dart';
import 'product_entity.dart';

class HomeSectionsEntity extends Equatable {
  final String serverTime;
  final List<ProductEntity> flashDeals;
  final List<CategoryEntity> categories;
  final List<ProductEntity> topSellers;
  final List<ProductEntity> caveOriginals;

  const HomeSectionsEntity({
    required this.serverTime,
    required this.flashDeals,
    required this.categories,
    required this.topSellers,
    required this.caveOriginals,
  });

  @override
  List<Object?> get props => [serverTime, flashDeals, categories, topSellers, caveOriginals];
}
