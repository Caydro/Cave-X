import '../entities/hardware_component_entity.dart';
import '../entities/hardware_facets_entity.dart';
import '../entities/hardware_type_entity.dart';

abstract class HardwareExplorerRepository {
  Future<List<HardwareTypeEntity>> getTypes();

  Future<PaginatedHardwareComponentsEntity> getComponentsByType({
    required String typeCode,
    String? cursor,
    int limit = 20,
    String? sort,
    int? releaseYear,
    int? manufacturerId,
    String? segment,
    Map<String, dynamic>? specFilters,
  });

  Future<HardwareComponentEntity> getComponentDetail({
    required String typeCode,
    required String slug,
  });

  Future<PaginatedHardwareComponentsEntity> getSimilarComponents({
    required int componentId,
    String? cursor,
    int limit = 10,
  });

  Future<HardwareFacetsEntity> getFacets(String typeCode);

  Future<PaginatedHardwareComponentsEntity> searchHardware({
    required String query,
    String? typeCode,
    String? cursor,
    int limit = 20,
  });
}
