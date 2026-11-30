import 'package:equatable/equatable.dart';

class BuilderComponentEntity extends Equatable {
  final int id;
  final String uuid;
  final String slug;
  final String sku;
  final String nameEn;
  final String nameAr;
  final int basePricePiastres;
  final int? salePricePiastres;
  final bool isInStock;
  final String? primaryImage;
  final String? brandName;
  final String categoryName;
  final Map<String, dynamic> attributes;

  const BuilderComponentEntity({
    required this.id,
    required this.uuid,
    required this.slug,
    required this.sku,
    required this.nameEn,
    required this.nameAr,
    required this.basePricePiastres,
    this.salePricePiastres,
    required this.isInStock,
    this.primaryImage,
    this.brandName,
    required this.categoryName,
    required this.attributes,
  });

  int get effectivePricePiastres => salePricePiastres ?? basePricePiastres;
  double get priceInEgp => effectivePricePiastres / 100.0;

  String? getAttribute(String key) {
    final attr = attributes[key];
    if (attr is Map) {
      return attr['value']?.toString();
    }
    return attr?.toString();
  }

  @override
  List<Object?> get props => [
        id,
        uuid,
        slug,
        sku,
        nameEn,
        nameAr,
        basePricePiastres,
        salePricePiastres,
        isInStock,
        primaryImage,
        brandName,
        categoryName,
        attributes,
      ];
}
