import '../../domain/entities/hardware_component_entity.dart';
import '../../domain/entities/hardware_facets_entity.dart';
import '../../domain/entities/hardware_type_entity.dart';
import '../../domain/repositories/hardware_explorer_repository.dart';
import '../datasources/hardware_explorer_remote_datasource.dart';

class HardwareExplorerRepositoryImpl implements HardwareExplorerRepository {
  final HardwareExplorerRemoteDataSource remoteDataSource;

  HardwareExplorerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<HardwareTypeEntity>> getTypes() {
    return remoteDataSource.getTypes();
  }

  @override
  Future<PaginatedHardwareComponentsEntity> getComponentsByType({
    required String typeCode,
    String? cursor,
    int limit = 20,
    String? sort,
    int? releaseYear,
    int? manufacturerId,
    String? segment,
    Map<String, dynamic>? specFilters,
  }) {
    return remoteDataSource.getComponentsByType(
      typeCode: typeCode,
      cursor: cursor,
      limit: limit,
      sort: sort,
      releaseYear: releaseYear,
      manufacturerId: manufacturerId,
      segment: segment,
      specFilters: specFilters,
    );
  }

  @override
  Future<HardwareComponentEntity> getComponentDetail({
    required String typeCode,
    required String slug,
  }) {
    return remoteDataSource.getComponentDetail(
      typeCode: typeCode,
      slug: slug,
    );
  }

  @override
  Future<PaginatedHardwareComponentsEntity> getSimilarComponents({
    required int componentId,
    String? cursor,
    int limit = 10,
  }) {
    return remoteDataSource.getSimilarComponents(
      componentId: componentId,
      cursor: cursor,
      limit: limit,
    );
  }

  @override
  Future<HardwareFacetsEntity> getFacets(String typeCode) {
    return remoteDataSource.getFacets(typeCode);
  }

  @override
  Future<PaginatedHardwareComponentsEntity> searchHardware({
    required String query,
    String? typeCode,
    String? cursor,
    int limit = 20,
  }) {
    return remoteDataSource.searchHardware(
      query: query,
      typeCode: typeCode,
      cursor: cursor,
      limit: limit,
    );
  }
}
