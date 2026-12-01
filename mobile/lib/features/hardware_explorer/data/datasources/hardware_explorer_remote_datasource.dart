import 'package:cave_x/core/network/api_client.dart';

import '../models/hardware_component_model.dart';

abstract class HardwareExplorerRemoteDataSource {
  Future<List<HardwareTypeModel>> getTypes();

  Future<PaginatedHardwareComponentsModel> getComponentsByType({
    required String typeCode,
    String? cursor,
    int limit = 20,
    String? sort,
    int? releaseYear,
    int? manufacturerId,
    String? segment,
    Map<String, dynamic>? specFilters,
  });

  Future<HardwareComponentModel> getComponentDetail({
    required String typeCode,
    required String slug,
  });

  Future<PaginatedHardwareComponentsModel> getSimilarComponents({
    required int componentId,
    String? cursor,
    int limit = 10,
  });

  Future<HardwareFacetsModel> getFacets(String typeCode);

  Future<PaginatedHardwareComponentsModel> searchHardware({
    required String query,
    String? typeCode,
    String? cursor,
    int limit = 20,
  });
}

class HardwareExplorerRemoteDataSourceImpl
    implements HardwareExplorerRemoteDataSource {
  final ApiClient apiClient;

  HardwareExplorerRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<HardwareTypeModel>> getTypes() async {
    final response = await apiClient.get<Map<String, dynamic>>('hardware/types');
    final body = response.data ?? <String, dynamic>{};
    final rawList = body['data'] is List
        ? body['data'] as List<dynamic>
        : (body['types'] is List ? body['types'] as List<dynamic> : const []);
    return rawList
        .whereType<Map>()
        .map((e) => HardwareTypeModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<PaginatedHardwareComponentsModel> getComponentsByType({
    required String typeCode,
    String? cursor,
    int limit = 20,
    String? sort,
    int? releaseYear,
    int? manufacturerId,
    String? segment,
    Map<String, dynamic>? specFilters,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (releaseYear != null) 'release_year': releaseYear,
      if (manufacturerId != null) 'manufacturer_id': manufacturerId,
      if (segment != null && segment.isNotEmpty) 'segment': segment,
      if (specFilters != null) ...specFilters,
    };

    final response = await apiClient.get<Map<String, dynamic>>(
      'hardware/$typeCode',
      queryParameters: queryParams,
    );
    final body = response.data ?? <String, dynamic>{};
    return PaginatedHardwareComponentsModel.fromJson(
      body,
      fallbackTypeCode: typeCode,
    );
  }

  @override
  Future<HardwareComponentModel> getComponentDetail({
    required String typeCode,
    required String slug,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'hardware/$typeCode/$slug',
    );
    final body = response.data ?? <String, dynamic>{};
    final data = body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : body;
    return HardwareComponentModel.fromJson(data, fallbackTypeCode: typeCode);
  }

  @override
  Future<PaginatedHardwareComponentsModel> getSimilarComponents({
    required int componentId,
    String? cursor,
    int limit = 10,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final response = await apiClient.get<Map<String, dynamic>>(
      'hardware/$componentId/similar',
      queryParameters: queryParams,
    );
    final body = response.data ?? <String, dynamic>{};
    return PaginatedHardwareComponentsModel.fromJson(body);
  }

  @override
  Future<HardwareFacetsModel> getFacets(String typeCode) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'hardware/facets/$typeCode',
    );
    final body = response.data ?? <String, dynamic>{};
    return HardwareFacetsModel.fromJson(body);
  }

  @override
  Future<PaginatedHardwareComponentsModel> searchHardware({
    required String query,
    String? typeCode,
    String? cursor,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'q': query.trim(),
      'limit': limit,
      if (typeCode != null && typeCode.isNotEmpty) 'type': typeCode,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final response = await apiClient.get<Map<String, dynamic>>(
      'search/hardware',
      queryParameters: queryParams,
    );
    final body = response.data ?? <String, dynamic>{};
    return PaginatedHardwareComponentsModel.fromJson(
      body,
      fallbackTypeCode: typeCode,
    );
  }
}
