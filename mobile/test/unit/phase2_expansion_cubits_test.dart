import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/smart_builder/domain/entities/build_report_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/laptop_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/software_compatibility_entity.dart';
import 'package:cave_x/features/smart_builder/domain/repositories/smart_builder_repository.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/can_i_run_it_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/can_i_run_it_state.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/laptop_finder_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/laptop_finder_state.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/report_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/report_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSmartBuilderRepository extends Mock
    implements SmartBuilderRepository {}

void main() {
  late MockSmartBuilderRepository mockRepo;

  const tLaptop1 = LaptopModelEntity(
    id: 1,
    displayName: 'ROG Zephyrus G16',
    slug: 'rog-zephyrus-g16',
    manufacturerName: 'ASUS',
    category: 'gaming',
    screenSizeIn: 16.0,
    resolution: '2560x1600',
    refreshHz: 240,
    weightKg: 1.85,
    batteryWh: 90.0,
    headlineScore: 91.5,
  );

  const tLaptop2 = LaptopModelEntity(
    id: 2,
    displayName: 'ThinkPad X1 Carbon Gen 12',
    slug: 'thinkpad-x1-carbon-g12',
    manufacturerName: 'Lenovo',
    category: 'ultrabook',
    screenSizeIn: 14.0,
    resolution: '1920x1200',
    refreshHz: 60,
    weightKg: 1.09,
    batteryWh: 57.0,
    headlineScore: 84.0,
  );

  const tLaptopDetail = LaptopModelEntity(
    id: 1,
    displayName: 'ROG Zephyrus G16',
    slug: 'rog-zephyrus-g16',
    manufacturerName: 'ASUS',
    category: 'gaming',
    configurations: [
      LaptopConfigurationEntity(
        id: 55,
        laptopId: 1,
        sku: 'GU605MI-01',
        cpuId: 301,
        cpuName: 'Core Ultra 9 185H',
        gpuId: 401,
        gpuName: 'RTX 4070 Laptop',
        ramGb: 32,
        storageGb: 1000,
        storageKind: 'NVMe',
        gpuTgpW: 115,
      ),
    ],
  );

  const tSoftware1 = SoftwareTitleEntity(
    id: 10,
    name: 'Cyberpunk 2077',
    kind: 'game',
    vendor: 'CD Projekt Red',
    releaseYear: 2020,
  );

  const tSoftware2 = SoftwareTitleEntity(
    id: 11,
    name: 'Blender',
    kind: 'creative',
    vendor: 'Blender Foundation',
    releaseYear: 2024,
  );

  const tCanIRunResult = CanIRunResultEntity(
    results: [
      SoftwareCheckEntryEntity(
        software: tSoftware1,
        overallStatus: 'pass',
        tierResults: [
          SoftwareTierResultEntity(
            tier: 'minimum',
            status: 'pass',
            targetResolution: '1080p',
            targetFps: 30,
            deltas: [
              SoftwareSpecDeltaEntity(
                metric: 'gpu',
                status: 'pass',
                message: 'GPU exceeds minimum requirement (+42%).',
              ),
            ],
          ),
          SoftwareTierResultEntity(
            tier: 'recommended',
            status: 'pass',
            targetResolution: '1080p',
            targetFps: 60,
          ),
          SoftwareTierResultEntity(
            tier: 'ultra',
            status: 'marginal',
            targetResolution: '1440p',
            targetFps: 60,
            deltas: [
              SoftwareSpecDeltaEntity(
                metric: 'vram',
                status: 'marginal',
                message: '8GB VRAM is tight for 1440p Ultra RT.',
              ),
            ],
          ),
        ],
      ),
    ],
  );

  const tLaptopReport = BuildReportEntity(
    meta: ReportMetaEntity(buildHash: 'lap55', locale: 'en'),
    summary: ReportSummaryEntity(
      overallScore: 89.0,
      verdict: 'Excellent',
      isCompatible: true,
      compatibilityStatus: 'ok',
    ),
    shareToken: 'share-lap-55',
    buildName: 'ROG Zephyrus G16',
    buildKind: 'laptop',
  );

  setUp(() {
    mockRepo = MockSmartBuilderRepository();
  });

  group('LaptopFinderCubit', () {
    blocTest<LaptopFinderCubit, LaptopFinderState>(
      'loadInitial emits Loading then Loaded with cursor pagination',
      build: () {
        when(() => mockRepo.getLaptops(
              category: any(named: 'category'),
              ramGb: any(named: 'ramGb'),
              minRefreshHz: any(named: 'minRefreshHz'),
              maxWeightKg: any(named: 'maxWeightKg'),
              searchQuery: any(named: 'searchQuery'),
              manufacturerId: any(named: 'manufacturerId'),
              cursor: any(named: 'cursor'),
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedLaptopsEntity(
            items: [tLaptop1],
            nextCursor: 'cur_2',
            hasMore: true,
          ),
        );
        return LaptopFinderCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(),
      expect: () => [
        const LaptopFinderLoading(),
        const LaptopFinderLoaded(
          laptops: [tLaptop1],
          nextCursor: 'cur_2',
          hasMore: true,
        ),
      ],
    );

    blocTest<LaptopFinderCubit, LaptopFinderState>(
      'selectCategory & loadMore filter and append paginated laptops',
      build: () {
        when(() => mockRepo.getLaptops(
              category: 'gaming',
              ramGb: any(named: 'ramGb'),
              minRefreshHz: any(named: 'minRefreshHz'),
              maxWeightKg: any(named: 'maxWeightKg'),
              searchQuery: any(named: 'searchQuery'),
              manufacturerId: any(named: 'manufacturerId'),
              cursor: null,
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedLaptopsEntity(
            items: [tLaptop1],
            nextCursor: 'cur_2',
            hasMore: true,
          ),
        );
        when(() => mockRepo.getLaptops(
              category: 'gaming',
              ramGb: any(named: 'ramGb'),
              minRefreshHz: any(named: 'minRefreshHz'),
              maxWeightKg: any(named: 'maxWeightKg'),
              searchQuery: any(named: 'searchQuery'),
              manufacturerId: any(named: 'manufacturerId'),
              cursor: 'cur_2',
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedLaptopsEntity(
            items: [tLaptop2],
            nextCursor: null,
            hasMore: false,
          ),
        );
        return LaptopFinderCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.selectCategory('gaming');
        await cubit.loadMore();
      },
      expect: () => [
        const LaptopFinderLoading(activeCategory: 'gaming'),
        const LaptopFinderLoaded(
          laptops: [tLaptop1],
          activeCategory: 'gaming',
          nextCursor: 'cur_2',
          hasMore: true,
        ),
        const LaptopFinderLoaded(
          laptops: [tLaptop1],
          activeCategory: 'gaming',
          nextCursor: 'cur_2',
          hasMore: true,
          isLoadingMore: true,
        ),
        const LaptopFinderLoaded(
          laptops: [tLaptop1, tLaptop2],
          activeCategory: 'gaming',
          nextCursor: null,
          hasMore: false,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<LaptopFinderCubit, LaptopFinderState>(
      'loadLaptopDetail loads full configurations for selected laptop',
      build: () {
        when(() => mockRepo.getLaptops(
              category: any(named: 'category'),
              ramGb: any(named: 'ramGb'),
              minRefreshHz: any(named: 'minRefreshHz'),
              maxWeightKg: any(named: 'maxWeightKg'),
              searchQuery: any(named: 'searchQuery'),
              manufacturerId: any(named: 'manufacturerId'),
              cursor: any(named: 'cursor'),
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedLaptopsEntity(items: [tLaptop1]),
        );
        when(() => mockRepo.getLaptopDetail(slug: 'rog-zephyrus-g16'))
            .thenAnswer((_) async => tLaptopDetail);
        return LaptopFinderCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.loadInitial();
        await cubit.loadLaptopDetail(tLaptop1);
      },
      verify: (cubit) {
        final state = cubit.state as LaptopFinderLoaded;
        expect(state.selectedLaptopDetail, tLaptopDetail);
        expect(state.selectedLaptopDetail!.configurations.length, 1);
      },
    );

    blocTest<LaptopFinderCubit, LaptopFinderState>(
      'loadInitial emits LaptopFinderError on ServerException',
      build: () {
        when(() => mockRepo.getLaptops(
              category: any(named: 'category'),
              ramGb: any(named: 'ramGb'),
              minRefreshHz: any(named: 'minRefreshHz'),
              maxWeightKg: any(named: 'maxWeightKg'),
              searchQuery: any(named: 'searchQuery'),
              manufacturerId: any(named: 'manufacturerId'),
              cursor: any(named: 'cursor'),
              limit: any(named: 'limit'),
            )).thenThrow(const ServerException(message: 'Server unavailable'));
        return LaptopFinderCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(),
      expect: () => [
        const LaptopFinderLoading(),
        const LaptopFinderError(message: 'Server unavailable'),
      ],
    );
  });

  group('CanIRunItCubit', () {
    blocTest<CanIRunItCubit, CanIRunItState>(
      'init loads software list and checkCompatibility checks against componentIds',
      build: () {
        when(() => mockRepo.getSoftwareTitles(
              kind: any(named: 'kind'),
              searchQuery: any(named: 'searchQuery'),
              cursor: any(named: 'cursor'),
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedSoftwareTitlesEntity(
            items: [tSoftware1, tSoftware2],
            hasMore: false,
          ),
        );
        when(() => mockRepo.checkCanIRun(
              componentIds: [101, 201],
              laptopConfigurationId: null,
              softwareId: 10,
              searchQuery: null,
            )).thenAnswer((_) async => tCanIRunResult);
        return CanIRunItCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.init(componentIds: const [101, 201]);
        await cubit.checkCompatibility(tSoftware1);
      },
      verify: (cubit) {
        expect(cubit.state.softwareList, [tSoftware1, tSoftware2]);
        expect(cubit.state.selectedSoftware, tSoftware1);
        expect(cubit.state.checkResult, tCanIRunResult);
        expect(cubit.state.isChecking, false);
      },
    );

    blocTest<CanIRunItCubit, CanIRunItState>(
      'checkCompatibility passes laptopConfigurationId when initialized for laptop',
      build: () {
        when(() => mockRepo.getSoftwareTitles(
              kind: any(named: 'kind'),
              searchQuery: any(named: 'searchQuery'),
              cursor: any(named: 'cursor'),
              limit: any(named: 'limit'),
            )).thenAnswer(
          (_) async => const PaginatedSoftwareTitlesEntity(items: [tSoftware1]),
        );
        when(() => mockRepo.checkCanIRun(
              componentIds: const [],
              laptopConfigurationId: 55,
              softwareId: 10,
              searchQuery: null,
            )).thenAnswer((_) async => tCanIRunResult);
        return CanIRunItCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.init(laptopConfigurationId: 55);
        await cubit.checkCompatibility(tSoftware1);
      },
      verify: (cubit) {
        verify(() => mockRepo.checkCanIRun(
              componentIds: const [],
              laptopConfigurationId: 55,
              softwareId: 10,
              searchQuery: null,
            )).called(1);
        expect(cubit.state.checkResult, tCanIRunResult);
      },
    );

    blocTest<CanIRunItCubit, CanIRunItState>(
      'checkCompatibility emits checkError when no build or laptop is selected',
      build: () => CanIRunItCubit(repository: mockRepo),
      act: (cubit) => cubit.checkCompatibility(tSoftware1),
      verify: (cubit) {
        expect(cubit.state.checkError, isNotNull);
        verifyNever(() => mockRepo.checkCanIRun(
              componentIds: any(named: 'componentIds'),
              laptopConfigurationId: any(named: 'laptopConfigurationId'),
              softwareId: any(named: 'softwareId'),
              searchQuery: any(named: 'searchQuery'),
            ));
      },
    );
  });

  group('ReportCubit (Laptop Configuration)', () {
    blocTest<ReportCubit, ReportState>(
      'generateReport succeeds with laptopConfigurationId even when componentIds is empty',
      build: () {
        when(() => mockRepo.generateReport(
              componentIds: const [],
              laptopConfigurationId: 55,
              workloadCode: null,
              locale: 'en',
              forceRefresh: false,
            )).thenAnswer((_) async => tLaptopReport);
        return ReportCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.generateReport(
        componentIds: const [],
        laptopConfigurationId: 55,
      ),
      expect: () => [
        const ReportLoading(),
        const ReportLoaded(report: tLaptopReport),
      ],
    );
  });
}
