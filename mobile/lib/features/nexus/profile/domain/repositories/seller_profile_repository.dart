import '../entities/seller_profile_entity.dart';

abstract class SellerProfileRepository {
  Future<SellerProfileEntity> fetchSellerProfile(int userId);

  Future<void> blockUser(int userId);

  Future<void> unblockUser(int userId);

  Future<void> submitReport({
    required String reportableType,
    required int reportableId,
    required ReportReason reason,
    String? details,
  });
}
