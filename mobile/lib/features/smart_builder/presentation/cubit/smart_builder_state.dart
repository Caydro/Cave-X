import 'package:equatable/equatable.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';
import '../../domain/entities/saved_user_build_entity.dart';
import '../../domain/entities/smart_compatibility_entity.dart';

enum SmartBuilderMode {
  customDesktop('custom_desktop'),
  myCurrentPc('my_pc');

  final String apiValue;
  const SmartBuilderMode(this.apiValue);

  static SmartBuilderMode fromApi(String? value) {
    return value == 'my_pc'
        ? SmartBuilderMode.myCurrentPc
        : SmartBuilderMode.customDesktop;
  }
}

class SmartBuilderState extends Equatable {
  final SmartBuilderMode mode;
  final Map<String, HardwareComponentEntity> selectedParts;
  final SmartCompatibilityEntity? compatibility;
  final bool isCheckingCompatibility;
  final String? selectedWorkloadCode;
  final List<SavedUserBuildEntity> savedBuilds;
  final bool isLoadingSavedBuilds;
  final bool isSavingBuild;
  final SavedUserBuildEntity? activeSavedBuild;
  final String? errorMessage;
  final String? successMessage;

  const SmartBuilderState({
    this.mode = SmartBuilderMode.customDesktop,
    this.selectedParts = const {},
    this.compatibility,
    this.isCheckingCompatibility = false,
    this.selectedWorkloadCode,
    this.savedBuilds = const [],
    this.isLoadingSavedBuilds = false,
    this.isSavingBuild = false,
    this.activeSavedBuild,
    this.errorMessage,
    this.successMessage,
  });

  List<int> get selectedComponentIds =>
      selectedParts.values.map((c) => c.id).toList();

  int get populatedCount => selectedParts.length;

  int get totalMsrpUsdCents => selectedParts.values
      .fold(0, (sum, part) => sum + (part.msrpUsdCents ?? 0));

  int get estimatedWattage => compatibility?.estimatedWattage ?? 0;

  int get recommendedPsuWattage => compatibility?.recommendedPsuWattage ?? 0;

  bool get canGenerateReport => selectedParts.isNotEmpty;

  SmartBuilderState copyWith({
    SmartBuilderMode? mode,
    Map<String, HardwareComponentEntity>? selectedParts,
    SmartCompatibilityEntity? compatibility,
    bool clearCompatibility = false,
    bool? isCheckingCompatibility,
    String? selectedWorkloadCode,
    bool clearWorkload = false,
    List<SavedUserBuildEntity>? savedBuilds,
    bool? isLoadingSavedBuilds,
    bool? isSavingBuild,
    SavedUserBuildEntity? activeSavedBuild,
    bool clearActiveSavedBuild = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return SmartBuilderState(
      mode: mode ?? this.mode,
      selectedParts: selectedParts ?? this.selectedParts,
      compatibility:
          clearCompatibility ? null : (compatibility ?? this.compatibility),
      isCheckingCompatibility:
          isCheckingCompatibility ?? this.isCheckingCompatibility,
      selectedWorkloadCode: clearWorkload
          ? null
          : (selectedWorkloadCode ?? this.selectedWorkloadCode),
      savedBuilds: savedBuilds ?? this.savedBuilds,
      isLoadingSavedBuilds: isLoadingSavedBuilds ?? this.isLoadingSavedBuilds,
      isSavingBuild: isSavingBuild ?? this.isSavingBuild,
      activeSavedBuild: clearActiveSavedBuild
          ? null
          : (activeSavedBuild ?? this.activeSavedBuild),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        mode,
        selectedParts,
        compatibility,
        isCheckingCompatibility,
        selectedWorkloadCode,
        savedBuilds,
        isLoadingSavedBuilds,
        isSavingBuild,
        activeSavedBuild,
        errorMessage,
        successMessage,
      ];
}
