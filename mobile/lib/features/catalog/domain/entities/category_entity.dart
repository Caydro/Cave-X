import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final int id;
  final String uuid;
  final String slug;
  final String name;
  final String nameEn;
  final String nameAr;
  final String? iconUrl;
  final String? bannerUrl;
  final int sortOrder;
  final List<CategoryEntity> children;

  const CategoryEntity({
    required this.id,
    required this.uuid,
    required this.slug,
    required this.name,
    required this.nameEn,
    required this.nameAr,
    this.iconUrl,
    this.bannerUrl,
    this.sortOrder = 0,
    this.children = const [],
  });

  @override
  List<Object?> get props => [id, uuid, slug, name, sortOrder, children];
}
