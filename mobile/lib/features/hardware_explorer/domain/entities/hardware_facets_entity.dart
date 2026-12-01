import 'package:equatable/equatable.dart';

class HardwareManufacturerFacetEntity extends Equatable {
  final int id;
  final String name;
  final String? slug;
  final int count;

  const HardwareManufacturerFacetEntity({
    required this.id,
    required this.name,
    this.slug,
    this.count = 0,
  });

  @override
  List<Object?> get props => [id, name, slug, count];
}

class HardwareFacetsEntity extends Equatable {
  final List<int> years;
  final List<HardwareManufacturerFacetEntity> manufacturers;
  final List<String> segments;
  final Map<String, List<dynamic>> specFacets;

  const HardwareFacetsEntity({
    this.years = const [],
    this.manufacturers = const [],
    this.segments = const [],
    this.specFacets = const {},
  });

  @override
  List<Object?> get props => [years, manufacturers, segments, specFacets];
}
