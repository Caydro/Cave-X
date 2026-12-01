import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/hardware_explorer/domain/entities/hardware_component_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/build_comparison_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/build_report_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/saved_user_build_entity.dart';
import 'package:cave_x/features/smart_builder/domain/entities/smart_compatibility_entity.dart';
import 'package:cave_x/features/smart_builder/domain/repositories/smart_builder_repository.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/compare_builds_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/compare_builds_state.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/compatible_picker_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/compatible_picker_state.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/report_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/report_state.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/smart_builder_cubit.dart';
import 'package:cave_x/features/smart_builder/presentation/cubit/smart_builder_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSmartBuilderRepository extends Mock
    implements SmartBuilderRepository {}

void main() {
  late MockSmartBuilderRepository mockRepo;

  const tCpu = HardwareComponentEntity(
    id: 101,
    typeCode: 'cpu',
    manufacturerId: 1,
    manufacturerName: 'AMD',
    displayName: 'Ryzen 7 9800X3D',
    slug: 'amd-ryzen-7-9800x3d',
    msrpUsdCents: 47900,
  );

  const tGpu = HardwareComponentEntity(
    id: 201,
    typeCode: 'gpu',
    manufacturerId: 3,
    manufacturerName: 'NVIDIA',
    displayName: 'GeForce RTX 4070 Super',
    slug: 'nvidia-rtx-4070-super',
    msrpUsdCents: 59900,
  );

  const tCompatOk = SmartCompatibilityEntity(
    overallStatus: 'ok',
    isCompatible: true,
    estimatedWattage: 410,
    recommendedPsuWattage: 513,
    summary: SmartCompatibilitySummaryEntity(ok: 3),
  );

  const tReport = BuildReportEntity(
    meta: ReportMetaEntity(buildHash: 'abc123', locale: 'en'),
    summary: ReportSummaryEntity(
      overallScore: 88.5,
      verdict: 'Excellent',
      isCompatible: true,
      compatibilityStatus: 'ok',
      totalMsrpUsdCents: 107800,
    ),
    power: ReportPowerEntity(
      estimatedWattage: 410,
      recommendedPsuWattage: 513,
      psuWattage: 750,
      headroomWatts: 340,
      headroomPct: 45.3,
      status: 'ok',
    ),
    workloads: [
      ReportWorkloadEntity(
        workloadCode: 'gaming_1440p',
        nameEn: '1440p Gaming',
        nameAr: 'ألعاب 1440p',
        name: '1440p Gaming',
        score: 91.0,
        verdict: 'Excellent',
        strengths: ['Strong GPU & CPU balance'],
      ),
    ],
    upgrades: [
      ReportUpgradeEntity(
        slot: 'gpu',
        recommendedComponentId: 205,
        recommendedComponentName: 'GeForce RTX 4080 Super',
        scoreBefore: 88.5,
        scoreAfter: 95.0,
        scoreGain: 6.5,
        hasStoreLink: true,
        storeLinks: [
          UpgradeStoreLinkEntity(storeProductId: 9001, isPrimary: true),
        ],
        reason: 'Upgrades GPU performance by +6.5 points.',
      ),
    ],
    disclaimers: ['Estimated wattage is derived from TDP ratings.'],
  );

  const tComparison = BuildComparisonEntity(
    buildA: tReport,
    buildB: tReport,
    deltas: ComparisonDeltasEntity(
      overallScoreDelta: 0.0,
      estimatedWattageDelta: 0,
      totalMsrpUsdCentsDelta: 0,
      winner: 'tie',
      workloads: [
        WorkloadDeltaEntity(
          workloadCode: 'gaming_1440p',
          name: '1440p Gaming',
          scoreA: 91.0,
          scoreB: 91.0,
          delta: 0.0,
          verdictA: 'Excellent',
          verdictB: 'Excellent',
        ),
      ],
    ),
  );

  setUp(() {
    mockRepo = MockSmartBuilderRepository();
  });

  group('SmartBuilderCubit', () {
    blocTest<SmartBuilderCubit, SmartBuilderState>(
      'selectPart updates selectedParts and triggers live compatibility check',
      build: () {
        when(() => mockRepo.checkCompatibility(componentIds: [101]))
            .thenAnswer((_) async => tCompatOk);
        return SmartBuilderCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.selectPart('cpu', tCpu),
      expect: () => [
        const SmartBuilderState(selectedParts: {'cpu': tCpu}),
        const SmartBuilderState(
          selectedParts: {'cpu': tCpu},
          isCheckingCompatibility: true,
        ),
        const SmartBuilderState(
          selectedParts: {'cpu': tCpu},
          compatibility: tCompatOk,
          isCheckingCompatibility: false,
        ),
      ],
    );

    blocTest<SmartBuilderCubit, SmartBuilderState>(
      'setMode switches between Custom Desktop and My Current PC',
      build: () => SmartBuilderCubit(repository: mockRepo),
      act: (cubit) => cubit.setMode(SmartBuilderMode.myCurrentPc),
      expect: () => [
        const SmartBuilderState(mode: SmartBuilderMode.myCurrentPc),
      ],
    );

    blocTest<SmartBuilderCubit, SmartBuilderState>(
      'saveBuild creates a new saved build and emits successMessage',
      build: () {
        when(() => mockRepo.checkCompatibility(componentIds: [101]))
            .thenAnswer((_) async => tCompatOk);
        when(() => mockRepo.createBuild(
              name: 'My Rig',
              kind: 'custom_desktop',
              items: any(named: 'items'),
              isPublic: false,
            )).thenAnswer(
          (_) async => const SavedUserBuildEntity(
            id: 77,
            name: 'My Rig',
            kind: 'custom_desktop',
            items: [SavedBuildItemEntity(slot: 'cpu', componentId: 101)],
          ),
        );
        return SmartBuilderCubit(repository: mockRepo);
      },
      act: (cubit) async {
        await cubit.selectPart('cpu', tCpu);
        await cubit.saveBuild(name: 'My Rig');
      },
      verify: (cubit) {
        expect(cubit.state.activeSavedBuild?.id, 77);
        expect(cubit.state.savedBuilds.length, 1);
        expect(cubit.state.successMessage, 'Build "My Rig" saved');
      },
    );
  });

  group('CompatiblePickerCubit', () {
    blocTest<CompatiblePickerCubit, CompatiblePickerState>(
      'loadInitial emits [Loading, Loaded] on success',
      build: () {
        when(() => mockRepo.getCompatibleComponents(
              typeCode: 'gpu',
              compatibleWithIds: [101],
              sort: 'newest',
              searchQuery: '',
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [tGpu],
            nextCursor: 'next_1',
            hasMore: true,
          ),
        );
        return CompatiblePickerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(
        typeCode: 'gpu',
        compatibleWithIds: const [101],
      ),
      expect: () => [
        const CompatiblePickerLoading(),
        const CompatiblePickerLoaded(
          items: [tGpu],
          nextCursor: 'next_1',
          hasMore: true,
        ),
      ],
    );

    blocTest<CompatiblePickerCubit, CompatiblePickerState>(
      'loadInitial emits [Loading, Empty] when no parts returned',
      build: () {
        when(() => mockRepo.getCompatibleComponents(
              typeCode: 'gpu',
              compatibleWithIds: const [],
              sort: 'newest',
              searchQuery: '',
            )).thenAnswer(
          (_) async => const PaginatedHardwareComponentsEntity(
            items: [],
            hasMore: false,
          ),
        );
        return CompatiblePickerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(typeCode: 'gpu'),
      expect: () => [
        const CompatiblePickerLoading(),
        const CompatiblePickerEmpty(),
      ],
    );

    blocTest<CompatiblePickerCubit, CompatiblePickerState>(
      'loadInitial emits [Loading, Error] on ServerException',
      build: () {
        when(() => mockRepo.getCompatibleComponents(
              typeCode: 'gpu',
              compatibleWithIds: const [],
              sort: 'newest',
              searchQuery: '',
            )).thenThrow(const ServerException(message: 'Server failure'));
        return CompatiblePickerCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadInitial(typeCode: 'gpu'),
      expect: () => [
        const CompatiblePickerLoading(),
        const CompatiblePickerError(message: 'Server failure'),
      ],
    );
  });

  group('ReportCubit', () {
    blocTest<ReportCubit, ReportState>(
      'generateReport emits [Loading, Loaded] and selects first workload',
      build: () {
        when(() => mockRepo.generateReport(
              componentIds: [101, 201],
              workloadCode: null,
              locale: 'en',
              forceRefresh: false,
            )).thenAnswer((_) async => tReport);
        return ReportCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.generateReport(componentIds: const [101, 201]),
      expect: () => [
        const ReportLoading(),
        const ReportLoaded(
          report: tReport,
          selectedWorkloadCode: 'gaming_1440p',
        ),
      ],
    );

    blocTest<ReportCubit, ReportState>(
      'loadSharedReport emits [Loading, Loaded] on valid token',
      build: () {
        when(() => mockRepo.getReportByShareToken(
              shareToken: 'tok_abc',
              locale: 'en',
            )).thenAnswer((_) async => tReport);
        return ReportCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadSharedReport(shareToken: 'tok_abc'),
      expect: () => [
        const ReportLoading(),
        const ReportLoaded(
          report: tReport,
          selectedWorkloadCode: 'gaming_1440p',
        ),
      ],
    );
  });

  group('CompareBuildsCubit', () {
    blocTest<CompareBuildsCubit, CompareBuildsState>(
      'compare emits [Loading, Loaded] on success',
      build: () {
        when(() => mockRepo.compareBuilds(
              buildAIds: [101],
              buildBIds: [201],
              workloadCode: null,
              locale: 'en',
            )).thenAnswer((_) async => tComparison);
        return CompareBuildsCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.compare(
        buildAIds: const [101],
        buildBIds: const [201],
      ),
      expect: () => [
        const CompareBuildsLoading(),
        const CompareBuildsLoaded(comparison: tComparison),
      ],
    );
  });
}
