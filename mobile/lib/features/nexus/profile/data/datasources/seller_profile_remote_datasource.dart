import '../../../../../core/network/api_client.dart';
import '../../domain/entities/seller_profile_entity.dart';
import '../models/seller_profile_model.dart';

abstract class SellerProfileRemoteDataSource {
  Future<SellerProfileModel> fetchSellerProfile(int userId);

  Future<void> blockUser(int userId);

  Future<void> unblockUser(int userId);

  Future<void> submitReport({
    required String reportableType,
    required int reportableId,
    required ReportReason reason,
    String? details,
  });
}

class SellerProfileRemoteDataSourceImpl
    implements SellerProfileRemoteDataSource {
  final ApiClient apiClient;

  SellerProfileRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic> _unwrapMap(Map<String, dynamic>? body) {
    if (body == null) return <String, dynamic>{};
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return body;
  }

  @override
  Future<SellerProfileModel> fetchSellerProfile(int userId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/users/$userId',
    );
    return SellerProfileModel.fromJson(_unwrapMap(response.data));
  }

  @override
  Future<void> blockUser(int userId) async {
    await apiClient.post<Map<String, dynamic>>(
      'nexus/users/$userId/block',
    );
  }

  @override
  Future<void> unblockUser(int userId) async {
    await apiClient.delete<Map<String, dynamic>>(
      'nexus/users/$userId/block',
    );
  }

  @override
  Future<void> submitReport({
    required String reportableType,
    required int reportableId,
    required ReportReason reason,
    String? details,
  }) async {
    await apiClient.post<Map<String, dynamic>>(
      'nexus/reports',
      data: {
        'reportable_type': reportableType,
        'reportable_id': reportableId,
        'reason': reason.value,
        if (details != null && details.trim().isNotEmpty)
          'details': details.trim(),
      },
    );
  }
}
