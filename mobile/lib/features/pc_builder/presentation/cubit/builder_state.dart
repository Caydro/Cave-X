import 'package:equatable/equatable.dart';
import '../../domain/entities/builder_component_entity.dart';
import '../../domain/entities/compatibility_entity.dart';

class BuilderState extends Equatable {
  final Map<String, BuilderComponentEntity> selectedComponents;
  final CompatibilityResultEntity? compatibility;
  final bool isValidating;
  final bool isSaving;
  final bool isAddingToCart;
  final String? lastSavedShareCode;
  final String? errorMessage;
  final String? cartSyncSuccessMessage;

  const BuilderState({
    this.selectedComponents = const {},
    this.compatibility,
    this.isValidating = false,
    this.isSaving = false,
    this.isAddingToCart = false,
    this.lastSavedShareCode,
    this.errorMessage,
    this.cartSyncSuccessMessage,
  });

  int get populatedCount => selectedComponents.length;

  int get totalPricePiastres {
    if (compatibility != null) return compatibility!.totalPricePiastres;
    int sum = 0;
    for (final comp in selectedComponents.values) {
      sum += comp.effectivePricePiastres;
    }
    return sum;
  }

  double get totalPriceInEgp => totalPricePiastres / 100.0;

  bool get isRigCompatible => compatibility?.isCompatible ?? true;

  BuilderState copyWith({
    Map<String, BuilderComponentEntity>? selectedComponents,
    CompatibilityResultEntity? compatibility,
    bool? isValidating,
    bool? isSaving,
    bool? isAddingToCart,
    String? lastSavedShareCode,
    String? errorMessage,
    String? cartSyncSuccessMessage,
    bool clearCompatibility = false,
    bool clearSavedShareCode = false,
    bool clearErrorMessage = false,
    bool clearCartSyncSuccessMessage = false,
  }) {
    return BuilderState(
      selectedComponents: selectedComponents ?? this.selectedComponents,
      compatibility: clearCompatibility ? null : (compatibility ?? this.compatibility),
      isValidating: isValidating ?? this.isValidating,
      isSaving: isSaving ?? this.isSaving,
      isAddingToCart: isAddingToCart ?? this.isAddingToCart,
      lastSavedShareCode: clearSavedShareCode ? null : (lastSavedShareCode ?? this.lastSavedShareCode),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      cartSyncSuccessMessage: clearCartSyncSuccessMessage ? null : (cartSyncSuccessMessage ?? this.cartSyncSuccessMessage),
    );
  }

  @override
  List<Object?> get props => [
        selectedComponents,
        compatibility,
        isValidating,
        isSaving,
        isAddingToCart,
        lastSavedShareCode,
        errorMessage,
        cartSyncSuccessMessage,
      ];
}
