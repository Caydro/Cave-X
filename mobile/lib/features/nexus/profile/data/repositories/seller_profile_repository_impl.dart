import '../../domain/entities/seller_profile_entity.dart';
import '../../domain/repositories/seller_profile_repository.dart';
import '../datasources/seller_profile_remote_datasource.dart';

class SellerProfileRepositoryImpl implements SellerProfileRepository {
  final SellerProfileRemoteDataSource remoteDataSource;

  SellerProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<SellerProfileEntity> fetchSellerProfile(int userId) =>
      remoteDataSource.fetchSellerProfile(userId);

  @override
  Future<void> blockUser(int userId) => remoteDataSource.blockUser(userId);

  @override
  Future<void> unblockUser(int userId) => remoteDataSource.unblockUser(userId);

  @override
  Future<void> submitReport({
    required String reportableType,
    required int reportableId,
    required ReportReason reason,
    String? details,
  }) =>
      remoteDataSource.submitReport(
        reportableType: reportableType,
        reportableId: reportableId,
        reason: reason,
        details: details,
      );
}
