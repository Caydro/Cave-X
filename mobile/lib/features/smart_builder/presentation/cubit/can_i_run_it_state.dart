import 'package:equatable/equatable.dart';
import '../../domain/entities/software_compatibility_entity.dart';

class CanIRunItState extends Equatable {
  final List<int> componentIds;
  final int? laptopConfigurationId;
  final String? targetLabel;

  final List<SoftwareTitleEntity> softwareList;
  final String? activeKind;
  final String searchQuery;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingSoftware;
  final bool isLoadingMore;
  final String? softwareError;

  final SoftwareTitleEntity? selectedSoftware;
  final bool isChecking;
  final CanIRunResultEntity? checkResult;
  final String? checkError;

  const CanIRunItState({
    this.componentIds = const [],
    this.laptopConfigurationId,
    this.targetLabel,
    this.softwareList = const [],
    this.activeKind,
    this.searchQuery = '',
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingSoftware = false,
    this.isLoadingMore = false,
    this.softwareError,
    this.selectedSoftware,
    this.isChecking = false,
    this.checkResult,
    this.checkError,
  });

  bool get hasHardwareTarget =>
      componentIds.isNotEmpty || laptopConfigurationId != null;

  CanIRunItState copyWith({
    List<int>? componentIds,
    int? laptopConfigurationId,
    bool clearLaptopConfig = false,
    String? targetLabel,
    List<SoftwareTitleEntity>? softwareList,
    String? activeKind,
    bool clearKind = false,
    String? searchQuery,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingSoftware,
    bool? isLoadingMore,
    String? softwareError,
    bool clearSoftwareError = false,
    SoftwareTitleEntity? selectedSoftware,
    bool clearSelectedSoftware = false,
    bool? isChecking,
    CanIRunResultEntity? checkResult,
    bool clearCheckResult = false,
    String? checkError,
    bool clearCheckError = false,
  }) {
    return CanIRunItState(
      componentIds: componentIds ?? this.componentIds,
      laptopConfigurationId: clearLaptopConfig
          ? null
          : (laptopConfigurationId ?? this.laptopConfigurationId),
      targetLabel: targetLabel ?? this.targetLabel,
      softwareList: softwareList ?? this.softwareList,
      activeKind: clearKind ? null : (activeKind ?? this.activeKind),
      searchQuery: searchQuery ?? this.searchQuery,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingSoftware: isLoadingSoftware ?? this.isLoadingSoftware,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      softwareError:
          clearSoftwareError ? null : (softwareError ?? this.softwareError),
      selectedSoftware: clearSelectedSoftware
          ? null
          : (selectedSoftware ?? this.selectedSoftware),
      isChecking: isChecking ?? this.isChecking,
      checkResult: clearCheckResult ? null : (checkResult ?? this.checkResult),
      checkError: clearCheckError ? null : (checkError ?? this.checkError),
    );
  }

  @override
  List<Object?> get props => [
        componentIds,
        laptopConfigurationId,
        targetLabel,
        softwareList,
        activeKind,
        searchQuery,
        nextCursor,
        hasMore,
        isLoadingSoftware,
        isLoadingMore,
        softwareError,
        selectedSoftware,
        isChecking,
        checkResult,
        checkError,
      ];
}
