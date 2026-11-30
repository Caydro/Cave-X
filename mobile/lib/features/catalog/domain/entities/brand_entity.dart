import 'package:equatable/equatable.dart';

class BrandEntity extends Equatable {
  final int id;
  final String uuid;
  final String slug;
  final String name;
  final String? logoUrl;
  final String? website;

  const BrandEntity({
    required this.id,
    required this.uuid,
    required this.slug,
    required this.name,
    this.logoUrl,
    this.website,
  });

  @override
  List<Object?> get props => [id, uuid, slug, name, logoUrl, website];
}
