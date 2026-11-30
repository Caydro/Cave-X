import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/features/pc_builder/domain/entities/builder_component_entity.dart';
import 'package:cave_x/features/pc_builder/domain/entities/compatibility_entity.dart';
import 'package:cave_x/features/pc_builder/domain/repositories/builder_repository.dart';
import 'package:cave_x/features/pc_builder/presentation/cubit/builder_cubit.dart';
import 'package:cave_x/features/pc_builder/presentation/cubit/builder_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBuilderRepository extends Mock implements BuilderRepository {}

void main() {
  late MockBuilderRepository mockRepository;
  late BuilderCubit builderCubit;

  const tCpu = BuilderComponentEntity(
    id: 2,
    uuid: 'cpu-uuid-1',
    slug: 'amd-ryzen-7-7800x3d',
    sku: 'CPU-AMD-7800X3D',
    nameEn: 'AMD Ryzen 7 7800X3D',
    nameAr: 'رايزن 7 7800X3D',
    basePricePiastres: 2250000,
    salePricePiastres: 2099900,
    isInStock: true,
    categoryName: 'Processors (CPU)',
    attributes: {'socket': 'AM5', 'tdp_watts': '120'},
  );

  const tCompatibility = CompatibilityResultEntity(
    isCompatible: true,
    totalPricePiastres: 2099900,
    totalTdpWatts: 190,
    recommendedPsuWatts: 550,
    psuLoadPercentage: 35,
    populatedSlotsCount: 1,
    checks: [
      CompatibilityCheckEntity(
        key: 'socket',
        status: 'pass',
        title: 'Socket Match: AM5',
        description: 'Native support.',
      ),
    ],
  );

  setUp(() {
    mockRepository = MockBuilderRepository();
    builderCubit = BuilderCubit(repository: mockRepository);
  });

  tearDown(() {
    builderCubit.close();
  });

  test('initial state has empty selectedComponents and null compatibility', () {
    expect(builderCubit.state, equals(const BuilderState()));
    expect(builderCubit.state.populatedCount, equals(0));
    expect(builderCubit.state.totalPriceInEgp, equals(0.0));
  });

  group('selectComponent & removeComponent', () {
    blocTest<BuilderCubit, BuilderState>(
      'selectComponent updates selectedComponents and triggers validation',
      build: () {
        when(() => mockRepository.validateRig({'cpu': 2}))
            .thenAnswer((_) async => tCompatibility);
        return builderCubit;
      },
      act: (cubit) => cubit.selectComponent('cpu', tCpu),
      expect: () => [
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
        ),
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          isValidating: true,
        ),
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          compatibility: tCompatibility,
          isValidating: false,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.validateRig({'cpu': 2})).called(1);
      },
    );

    blocTest<BuilderCubit, BuilderState>(
      'removeComponent removes component and clears compatibility when empty',
      build: () => builderCubit,
      seed: () => const BuilderState(
        selectedComponents: {'cpu': tCpu},
        compatibility: tCompatibility,
      ),
      act: (cubit) => cubit.removeComponent('cpu'),
      expect: () => [
        const BuilderState(
          selectedComponents: {},
          compatibility: null,
        ),
      ],
    );

    blocTest<BuilderCubit, BuilderState>(
      'clearRig resets state back to initial',
      build: () => builderCubit,
      seed: () => const BuilderState(
        selectedComponents: {'cpu': tCpu},
        compatibility: tCompatibility,
      ),
      act: (cubit) => cubit.clearRig(),
      expect: () => [
        const BuilderState(),
      ],
    );
  });

  group('saveRig & addRigToCart', () {
    blocTest<BuilderCubit, BuilderState>(
      'saveRig calls repository and updates lastSavedShareCode',
      build: () {
        when(() => mockRepository.saveRig('My Rig', {'cpu': 2})).thenAnswer(
          (_) async => {'share_code': 'CVX-RIG-7788'},
        );
        return builderCubit;
      },
      seed: () => const BuilderState(
        selectedComponents: {'cpu': tCpu},
        compatibility: tCompatibility,
      ),
      act: (cubit) => cubit.saveRig('My Rig'),
      expect: () => [
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          compatibility: tCompatibility,
          isSaving: true,
        ),
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          compatibility: tCompatibility,
          isSaving: false,
          lastSavedShareCode: 'CVX-RIG-7788',
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.saveRig('My Rig', {'cpu': 2})).called(1);
      },
    );

    blocTest<BuilderCubit, BuilderState>(
      'addRigToCart calls repository and sets cartSyncSuccessMessage',
      build: () {
        when(() => mockRepository.addRigToCart([2])).thenAnswer((_) async => 1);
        return builderCubit;
      },
      seed: () => const BuilderState(
        selectedComponents: {'cpu': tCpu},
        compatibility: tCompatibility,
      ),
      act: (cubit) => cubit.addRigToCart(),
      expect: () => [
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          compatibility: tCompatibility,
          isAddingToCart: true,
        ),
        const BuilderState(
          selectedComponents: {'cpu': tCpu},
          compatibility: tCompatibility,
          isAddingToCart: false,
          cartSyncSuccessMessage: '1 components added to cart!',
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.addRigToCart([2])).called(1);
      },
    );
  });
}
