import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/hardware_explorer/domain/entities/hardware_component_entity.dart';
import 'package:cave_x/features/hardware_explorer/domain/entities/hardware_facets_entity.dart';
import 'package:cave_x/features/hardware_explorer/domain/entities/hardware_type_entity.dart';
import 'package:cave_x/features/hardware_explorer/domain/repositories/hardware_explorer_repository.dart';
import 'package:cave_x/features/hardware_explorer/presentation/cubit/hardware_detail_cubit.dart';
import 'package:cave_x/features/hardware_explorer/presentation/cubit/hardware_detail_state.dart';
import 'package:cave_x/features/hardware_explorer/presentation/cubit/hardware_explorer_cubit.dart';
import 'package:cave_x/features/hardware_explorer/presentation/cubit/hardware_explorer_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHardwareExplorerRepository extends Mock
    implements HardwareExplorerRepository {}

void main() {
  late MockHardwareExplorerRepository mockRepo;

  const tTypes = [
    HardwareTypeEntity(id: 1, code: 'cpu', name: 'CPU', slug: 'cpu', count: 12),
    HardwareTypeEntity(id: 2, code: 'gpu', name: 'GPU', slug: 'gpu', count: 8),
  ];

  const tFacets = HardwareFacetsEntity(
    years: [2025, 2024],
    manufacturers: [
      HardwareManufacturerFacetEntity(id: 1, name: 'AMD', count: 6),
    ],
    segments: ['Desktop'],
  );

  const tCpu1 = HardwareComponentEntity(
    id: 101,
    typeCode: 'cpu',
    manufacturerId: 1,
    manufacturerName: 'AMD',
    displayName: 'Ryzen 7 9800X3D',
    slug: 'amd-ryzen-7-9800x3d',
    releaseYear: 2024,
    listSummary: HardwareListSummaryEntity(
      specs: {'socket': 'AM5', 'cores': '8C / 16T', 'tdp_w': 120},
      headlineScore: HardwareHeadlineScoreEntity(
        metricKey: 'gaming',
        score: 98,
        confidence: 'high',
      ),
    ),
  );

  const tCpu2 = HardwareComponentEntity(
    id: 102,
    typeCode: 'cpu',
    manufacturerId: 2,
    manufacturerName: 'Intel',
    displayName: 'Core Ultra 9 285K',
    slug: 'intel-core-ultra-9-285k',
    releaseYear: 2024,
  );

  const tGpu1 = HardwareComponentEntity(
    id: 201,
    typeCode: 'gpu',
    manufacturerId: 3,
    manufacturerName: 'NVIDIA',
    displayName: 'GeForce RTX 5090',
    slug: 'nvidia-rtx-5090',
    releaseYear: 2025,
  );

  setUp(() {
    mockRepo = MockHardwareExplorerRepository();
  });

  group('HardwareExplorerCubit', () {
    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'emits [Loading, Loaded] when loadInitial succeeds',
      build: () {
        when(() => mockRepo.getTypes()).thenAnswer((_) async => tTypes);
        when(() => mockRepo.getFacets('cpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tCpu1],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(),
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1],
          nextCursor: 'cursor_2',
          hasMore: true,
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'loadMore appends items and deduplicates by id',
      build: () {
        when(() => mockRepo.getTypes()).thenAnswer((_) async => tTypes);
        when(() => mockRepo.getFacets('cpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tCpu1],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        );
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              cursor: 'cursor_2',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tCpu1, tCpu2],
            nextCursor: null,
            hasMore: false,
          ),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.loadInitial();
        await cubit.loadMore();
      },
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1],
          nextCursor: 'cursor_2',
          hasMore: true,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1],
          nextCursor: 'cursor_2',
          hasMore: true,
          isLoadingMore: true,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1, tCpu2],
          nextCursor: null,
          hasMore: false,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'selectType switches tab and loads new type components',
      build: () {
        when(() => mockRepo.getFacets('gpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'gpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tGpu1],
            hasMore: false,
          ),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.selectType('gpu'),
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'gpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'gpu',
          types: HardwareExplorerCubit.defaultTypes,
          facets: tFacets,
          components: [tGpu1],
          hasMore: false,
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'onSearchChanged debounces 300ms and calls searchHardware',
      build: () {
        when(() => mockRepo.searchHardware(
              query: '9800X3D',
              typeCode: 'cpu',
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tCpu1],
            hasMore: false,
          ),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) async {
        cubit.onSearchChanged('9800');
        cubit.onSearchChanged('9800X3D');
        await Future<void>.delayed(const Duration(milliseconds: 350));
      },
      verify: (_) {
        verify(() => mockRepo.searchHardware(
              query: '9800X3D',
              typeCode: 'cpu',
            )).called(1);
      },
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
          components: [tCpu1],
          searchQuery: '9800X3D',
          hasMore: false,
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'toggleCompareSelection updates selectedForCompare',
      build: () {
        when(() => mockRepo.getTypes()).thenAnswer((_) async => tTypes);
        when(() => mockRepo.getFacets('cpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tCpu1, tCpu2],
            hasMore: false,
          ),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.loadInitial();
        cubit.toggleCompareSelection(tCpu1);
        cubit.toggleCompareSelection(tCpu2);
        cubit.clearCompareSelection();
      },
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1, tCpu2],
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1, tCpu2],
          selectedForCompare: [tCpu1],
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1, tCpu2],
          selectedForCompare: [tCpu1, tCpu2],
        ),
        const HardwareExplorerLoaded(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
          components: [tCpu1, tCpu2],
          selectedForCompare: [],
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'emits Empty when no components returned',
      build: () {
        when(() => mockRepo.getTypes()).thenAnswer((_) async => tTypes);
        when(() => mockRepo.getFacets('cpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(items: []),
        );
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(),
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerEmpty(
          activeTypeCode: 'cpu',
          types: tTypes,
          facets: tFacets,
        ),
      ],
    );

    blocTest<HardwareExplorerCubit, HardwareExplorerState>(
      'emits Error when repository throws ServerException',
      build: () {
        when(() => mockRepo.getTypes()).thenAnswer((_) async => tTypes);
        when(() => mockRepo.getFacets('cpu')).thenAnswer((_) async => tFacets);
        when(() => mockRepo.getComponentsByType(
              typeCode: 'cpu',
              sort: 'newest',
              releaseYear: null,
              manufacturerId: null,
              segment: null,
            )).thenThrow(const ServerException(message: 'Failed to load', statusCode: 500));
        return HardwareExplorerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(),
      expect: () => [
        const HardwareExplorerLoading(
          activeTypeCode: 'cpu',
          types: HardwareExplorerCubit.defaultTypes,
        ),
        const HardwareExplorerError(
          message: 'Failed to load',
          activeTypeCode: 'cpu',
          types: tTypes,
        ),
      ],
    );
  });

  group('HardwareDetailCubit', () {
    blocTest<HardwareDetailCubit, HardwareDetailState>(
      'emits [Loading, Loaded(isLoadingSimilar: true), Loaded(similarComponents)] when loadDetail succeeds',
      build: () {
        when(() => mockRepo.getComponentDetail(
              typeCode: 'cpu',
              slug: 'amd-ryzen-7-9800x3d',
            )).thenAnswer((_) async => tCpu1);
        when(() => mockRepo.getSimilarComponents(componentId: 101, limit: 8))
            .thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(items: [tCpu2]),
        );
        return HardwareDetailCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadDetail(
        typeCode: 'cpu',
        slug: 'amd-ryzen-7-9800x3d',
      ),
      expect: () => [
        const HardwareDetailLoading(),
        const HardwareDetailLoaded(
          component: tCpu1,
          isLoadingSimilar: true,
        ),
        const HardwareDetailLoaded(
          component: tCpu1,
          similarComponents: [tCpu2],
          isLoadingSimilar: false,
        ),
      ],
    );

    blocTest<HardwareDetailCubit, HardwareDetailState>(
      'emits [Loading, Error] when getComponentDetail throws NetworkException',
      build: () {
        when(() => mockRepo.getComponentDetail(
              typeCode: 'cpu',
              slug: 'amd-ryzen-7-9800x3d',
            )).thenThrow(const NetworkException('No connection'));
        return HardwareDetailCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadDetail(
        typeCode: 'cpu',
        slug: 'amd-ryzen-7-9800x3d',
      ),
      expect: () => [
        const HardwareDetailLoading(),
        const HardwareDetailError('No connection'),
      ],
    );
  });
}
