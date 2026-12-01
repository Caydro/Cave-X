import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../entities/build_comparison_entity.dart';
import '../entities/build_report_entity.dart';
import '../entities/laptop_entity.dart';
import '../entities/saved_user_build_entity.dart';
import '../entities/smart_compatibility_entity.dart';
import '../entities/software_compatibility_entity.dart';

abstract class SmartBuilderRepository {
  Future<PaginatedHardwareComponentsEntity> getCompatibleComponents({
    required String typeCode,
    List<int> compatibleWithIds = const [],
    String? cursor,
    int limit = 20,
    String sort = 'newest',
    String? searchQuery,
  });

  Future<SmartCompatibilityEntity> checkCompatibility({
    required List<int> componentIds,
  });

  Future<BuildReportEntity> generateReport({
    required List<int> componentIds,
    int? laptopConfigurationId,
    String? workloadCode,
    String locale = 'en',
    bool forceRefresh = false,
  });

  Future<BuildReportEntity> getReportByShareToken({
    required String shareToken,
    String locale = 'en',
  });

  Future<BuildComparisonEntity> compareBuilds({
    required List<int> buildAIds,
    required List<int> buildBIds,
    String? workloadCode,
    String locale = 'en',
  });

  Future<List<SavedUserBuildEntity>> getSavedBuilds();

  Future<SavedUserBuildEntity> createBuild({
    required String name,
    required String kind,
    required List<Map<String, dynamic>> items,
    bool isPublic = false,
  });

  Future<SavedUserBuildEntity> updateBuild({
    required int buildId,
    String? name,
    String? kind,
    List<Map<String, dynamic>>? items,
    bool? isPublic,
  });

  Future<void> deleteBuild({required int buildId});

  Future<PaginatedLaptopsEntity> getLaptops({
    String? category,
    int? ramGb,
    int? minRefreshHz,
    double? maxWeightKg,
    String? searchQuery,
    int? manufacturerId,
    String? cursor,
    int limit = 20,
  });

  Future<LaptopModelEntity> getLaptopDetail({required String slug});

  Future<PaginatedSoftwareTitlesEntity> getSoftwareTitles({
    String? kind,
    String? searchQuery,
    String? cursor,
    int limit = 20,
  });

  Future<CanIRunResultEntity> checkCanIRun({
    List<int> componentIds = const [],
    int? laptopConfigurationId,
    int? softwareId,
    String? searchQuery,
  });
}
