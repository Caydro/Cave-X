import '../../../../core/network/api_client.dart';
import '../models/builder_component_model.dart';
import '../models/compatibility_model.dart';

abstract class BuilderRemoteDataSource {
  Future<List<BuilderComponentModel>> getComponentsBySlot(String slot);
  Future<CompatibilityResultModel> validateRig(Map<String, int> components);
  Future<Map<String, dynamic>> saveRig(String title, Map<String, int> components);
  Future<int> addRigToCart(List<int> componentIds);
}

class BuilderRemoteDataSourceImpl implements BuilderRemoteDataSource {
  final ApiClient apiClient;

  BuilderRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<BuilderComponentModel>> getComponentsBySlot(String slot) async {
    final response = await apiClient.get('/builder/components', queryParameters: {'slot': slot});
    final data = response.data['data'] as Map<String, dynamic>;
    final items = data['components'] as List<dynamic>;

    return items
        .map((e) => BuilderComponentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CompatibilityResultModel> validateRig(Map<String, int> components) async {
    final response = await apiClient.post('/builder/validate', data: {
      'components': components,
    });
    final data = response.data['data'] as Map<String, dynamic>;
    return CompatibilityResultModel.fromJson(data);
  }

  @override
  Future<Map<String, dynamic>> saveRig(String title, Map<String, int> components) async {
    final response = await apiClient.post('/builder/save', data: {
      'title': title,
      'components': components,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  @override
  Future<int> addRigToCart(List<int> componentIds) async {
    final response = await apiClient.post('/builder/add-to-cart', data: {
      'component_ids': componentIds,
    });
    final data = response.data['data'] as Map<String, dynamic>;
    return data['added_items_count'] as int? ?? componentIds.length;
  }
}
