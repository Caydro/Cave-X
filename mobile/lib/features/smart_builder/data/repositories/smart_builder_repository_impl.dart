import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../../domain/entities/build_comparison_entity.dart';
import '../../domain/entities/build_report_entity.dart';
import '../../domain/entities/laptop_entity.dart';
import '../../domain/entities/saved_user_build_entity.dart';
import '../../domain/entities/smart_compatibility_entity.dart';
import '../../domain/entities/software_compatibility_entity.dart';
import '../../domain/repositories/smart_builder_repository.dart';
import '../datasources/smart_builder_remote_datasource.dart';

class SmartBuilderRepositoryImpl implements SmartBuilderRepository {
  final SmartBuilderRemoteDataSource remoteDataSource;

  SmartBuilderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedHardwareComponentsEntity> getCompatibleComponents({
    required String typeCode,
    List<int> compatibleWithIds = const [],
    String? cursor,
    int limit = 20,
    String sort = 'newest',
    String? searchQuery,
  }) {
    return remoteDataSource.getCompatibleComponents(
      typeCode: typeCode,
      compatibleWithIds: compatibleWithIds,
      cursor: cursor,
      limit: limit,
      sort: sort,
      searchQuery: searchQuery,
    );
  }

  @override
  Future<SmartCompatibilityEntity> checkCompatibility({
    required List<int> componentIds,
  }) {
    return remoteDataSource.checkCompatibility(componentIds: componentIds);
  }

  @override
  Future<BuildReportEntity> generateReport({
    required List<int> componentIds,
    int? laptopConfigurationId,
    String? workloadCode,
    String locale = 'en',
    bool forceRefresh = false,
  }) {
    return remoteDataSource.generateReport(
      componentIds: componentIds,
      laptopConfigurationId: laptopConfigurationId,
      workloadCode: workloadCode,
      locale: locale,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<BuildReportEntity> getReportByShareToken({
    required String shareToken,
    String locale = 'en',
  }) {
    return remoteDataSource.getReportByShareToken(
      shareToken: shareToken,
      locale: locale,
    );
  }

  @override
  Future<BuildComparisonEntity> compareBuilds({
    required List<int> buildAIds,
    required List<int> buildBIds,
    String? workloadCode,
    String locale = 'en',
  }) {
    return remoteDataSource.compareBuilds(
      buildAIds: buildAIds,
      buildBIds: buildBIds,
      workloadCode: workloadCode,
      locale: locale,
    );
  }

  @override
  Future<List<SavedUserBuildEntity>> getSavedBuilds() {
    return remoteDataSource.getSavedBuilds();
  }

  @override
  Future<SavedUserBuildEntity> createBuild({
    required String name,
    required String kind,
    required List<Map<String, dynamic>> items,
    bool isPublic = false,
  }) {
    return remoteDataSource.createBuild(
      name: name,
      kind: kind,
      items: items,
      isPublic: isPublic,
    );
  }

  @override
  Future<SavedUserBuildEntity> updateBuild({
    required int buildId,
    String? name,
    String? kind,
    List<Map<String, dynamic>>? items,
    bool? isPublic,
  }) {
    return remoteDataSource.updateBuild(
      buildId: buildId,
      name: name,
      kind: kind,
      items: items,
      isPublic: isPublic,
    );
  }

  @override
  Future<void> deleteBuild({required int buildId}) {
    return remoteDataSource.deleteBuild(buildId: buildId);
  }

  @override
  Future<PaginatedLaptopsEntity> getLaptops({
    String? category,
    int? ramGb,
    int? minRefreshHz,
    double? maxWeightKg,
    String? searchQuery,
    int? manufacturerId,
    String? cursor,
    int limit = 20,
  }) {
    return remoteDataSource.getLaptops(
      category: category,
      ramGb: ramGb,
      minRefreshHz: minRefreshHz,
      maxWeightKg: maxWeightKg,
      searchQuery: searchQuery,
      manufacturerId: manufacturerId,
      cursor: cursor,
      limit: limit,
    );
  }

  @override
  Future<LaptopModelEntity> getLaptopDetail({required String slug}) {
    return remoteDataSource.getLaptopDetail(slug: slug);
  }

  @override
  Future<PaginatedSoftwareTitlesEntity> getSoftwareTitles({
    String? kind,
    String? searchQuery,
    String? cursor,
    int limit = 20,
  }) {
    return remoteDataSource.getSoftwareTitles(
      kind: kind,
      searchQuery: searchQuery,
      cursor: cursor,
      limit: limit,
    );
  }

  @override
  Future<CanIRunResultEntity> checkCanIRun({
    List<int> componentIds = const [],
    int? laptopConfigurationId,
    int? softwareId,
    String? searchQuery,
  }) {
    return remoteDataSource.checkCanIRun(
      componentIds: componentIds,
      laptopConfigurationId: laptopConfigurationId,
      softwareId: softwareId,
      searchQuery: searchQuery,
    );
  }
}
