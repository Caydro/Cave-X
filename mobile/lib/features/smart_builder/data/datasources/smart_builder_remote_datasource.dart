import 'package:cave_x/core/network/api_client.dart';
import '../../../hardware_explorer/data/models/hardware_component_model.dart';
import '../models/build_comparison_model.dart';
import '../models/build_report_model.dart';
import '../models/saved_user_build_model.dart';
import '../models/smart_compatibility_model.dart';

abstract class SmartBuilderRemoteDataSource {
  Future<PaginatedHardwareComponentsModel> getCompatibleComponents({
    required String typeCode,
    List<int> compatibleWithIds = const [],
    String? cursor,
    int limit = 20,
    String sort = 'newest',
    String? searchQuery,
  });

  Future<SmartCompatibilityModel> checkCompatibility({
    required List<int> componentIds,
  });

  Future<BuildReportModel> generateReport({
    required List<int> componentIds,
    String? workloadCode,
    String locale = 'en',
    bool forceRefresh = false,
  });

  Future<BuildReportModel> getReportByShareToken({
    required String shareToken,
    String locale = 'en',
  });

  Future<BuildComparisonModel> compareBuilds({
    required List<int> buildAIds,
    required List<int> buildBIds,
    String? workloadCode,
    String locale = 'en',
  });

  Future<List<SavedUserBuildModel>> getSavedBuilds();

  Future<SavedUserBuildModel> createBuild({
    required String name,
    required String kind,
    required List<Map<String, dynamic>> items,
    bool isPublic = false,
  });

  Future<SavedUserBuildModel> updateBuild({
    required int buildId,
    String? name,
    String? kind,
    List<Map<String, dynamic>>? items,
    bool? isPublic,
  });

  Future<void> deleteBuild({required int buildId});
}

class SmartBuilderRemoteDataSourceImpl implements SmartBuilderRemoteDataSource {
  final ApiClient apiClient;

  SmartBuilderRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic> _extractDataMap(Map<String, dynamic>? body) {
    if (body == null) return const {};
    if (body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    return body;
  }

  @override
  Future<PaginatedHardwareComponentsModel> getCompatibleComponents({
    required String typeCode,
    List<int> compatibleWithIds = const [],
    String? cursor,
    int limit = 20,
    String sort = 'newest',
    String? searchQuery,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      'sort': sort,
      if (compatibleWithIds.isNotEmpty) 'compatible_with[]': compatibleWithIds,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      if (searchQuery != null && searchQuery.trim().isNotEmpty)
        'q': searchQuery.trim(),
    };

    final response = await apiClient.get<Map<String, dynamic>>(
      'builder/components/$typeCode',
      queryParameters: queryParams,
    );

    return PaginatedHardwareComponentsModel.fromJson(
      response.data ?? const <String, dynamic>{},
      fallbackTypeCode: typeCode,
    );
  }

  @override
  Future<SmartCompatibilityModel> checkCompatibility({
    required List<int> componentIds,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'builder/check',
      data: {'component_ids': componentIds},
    );

    return SmartCompatibilityModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<BuildReportModel> generateReport({
    required List<int> componentIds,
    String? workloadCode,
    String locale = 'en',
    bool forceRefresh = false,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'builder/report',
      data: {
        'component_ids': componentIds,
        if (workloadCode != null && workloadCode.isNotEmpty)
          'workload_code': workloadCode,
        'locale': locale,
        if (forceRefresh) 'force_refresh': true,
      },
    );

    return BuildReportModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<BuildReportModel> getReportByShareToken({
    required String shareToken,
    String locale = 'en',
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'builder/reports/$shareToken',
      queryParameters: {'locale': locale},
    );

    return BuildReportModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<BuildComparisonModel> compareBuilds({
    required List<int> buildAIds,
    required List<int> buildBIds,
    String? workloadCode,
    String locale = 'en',
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'builder/compare',
      data: {
        'build_a': buildAIds,
        'build_b': buildBIds,
        if (workloadCode != null && workloadCode.isNotEmpty)
          'workload_code': workloadCode,
        'locale': locale,
      },
    );

    return BuildComparisonModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<List<SavedUserBuildModel>> getSavedBuilds() async {
    final response = await apiClient.get<Map<String, dynamic>>('builds');
    final body = response.data ?? const <String, dynamic>{};
    final rawList = body['data'] is List ? body['data'] as List : const [];
    return rawList
        .whereType<Map>()
        .map((e) => SavedUserBuildModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<SavedUserBuildModel> createBuild({
    required String name,
    required String kind,
    required List<Map<String, dynamic>> items,
    bool isPublic = false,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'builds',
      data: {
        'name': name,
        'kind': kind,
        'is_public': isPublic,
        'items': items,
      },
    );

    return SavedUserBuildModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<SavedUserBuildModel> updateBuild({
    required int buildId,
    String? name,
    String? kind,
    List<Map<String, dynamic>>? items,
    bool? isPublic,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      'builds/$buildId',
      data: {
        if (name != null) 'name': name,
        if (kind != null) 'kind': kind,
        if (isPublic != null) 'is_public': isPublic,
        if (items != null) 'items': items,
      },
    );

    return SavedUserBuildModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<void> deleteBuild({required int buildId}) async {
    await apiClient.delete<Map<String, dynamic>>('builds/$buildId');
  }
}
