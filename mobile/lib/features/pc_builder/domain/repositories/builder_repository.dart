import '../entities/builder_component_entity.dart';
import '../entities/compatibility_entity.dart';

abstract class BuilderRepository {
  Future<List<BuilderComponentEntity>> getComponentsBySlot(String slot);
  Future<CompatibilityResultEntity> validateRig(Map<String, int> components);
  Future<Map<String, dynamic>> saveRig(String title, Map<String, int> components);
  Future<int> addRigToCart(List<int> componentIds);
}
