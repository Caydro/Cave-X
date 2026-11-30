import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/builder_component_entity.dart';
import '../../domain/entities/compatibility_entity.dart';
import '../../domain/repositories/builder_repository.dart';
import '../datasources/builder_remote_data_source.dart';

class BuilderRepositoryImpl implements BuilderRepository {
  final BuilderRemoteDataSource remoteDataSource;

  BuilderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<BuilderComponentEntity>> getComponentsBySlot(String slot) async {
    try {
      return await remoteDataSource.getComponentsBySlot(slot);
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(message: 'Failed to fetch components for $slot: $e');
    }
  }

  @override
  Future<CompatibilityResultEntity> validateRig(Map<String, int> components) async {
    try {
      return await remoteDataSource.validateRig(components);
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(message: 'Failed to validate rig configuration: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> saveRig(String title, Map<String, int> components) async {
    try {
      return await remoteDataSource.saveRig(title, components);
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(message: 'Failed to save rig: $e');
    }
  }

  @override
  Future<int> addRigToCart(List<int> componentIds) async {
    try {
      return await remoteDataSource.addRigToCart(componentIds);
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(message: 'Failed to sync components to cart: $e');
    }
  }
}
