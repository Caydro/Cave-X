import 'package:equatable/equatable.dart';
import '../../domain/entities/hardware_component_entity.dart';

abstract class HardwareDetailState extends Equatable {
  const HardwareDetailState();

  @override
  List<Object?> get props => [];
}

class HardwareDetailInitial extends HardwareDetailState {
  const HardwareDetailInitial();
}

class HardwareDetailLoading extends HardwareDetailState {
  const HardwareDetailLoading();
}

class HardwareDetailEmpty extends HardwareDetailState {
  const HardwareDetailEmpty();
}

class HardwareDetailLoaded extends HardwareDetailState {
  final HardwareComponentEntity component;
  final List<HardwareComponentEntity> similarComponents;
  final bool isLoadingSimilar;

  const HardwareDetailLoaded({
    required this.component,
    this.similarComponents = const [],
    this.isLoadingSimilar = false,
  });

  HardwareDetailLoaded copyWith({
    HardwareComponentEntity? component,
    List<HardwareComponentEntity>? similarComponents,
    bool? isLoadingSimilar,
  }) {
    return HardwareDetailLoaded(
      component: component ?? this.component,
      similarComponents: similarComponents ?? this.similarComponents,
      isLoadingSimilar: isLoadingSimilar ?? this.isLoadingSimilar,
    );
  }

  @override
  List<Object?> get props => [component, similarComponents, isLoadingSimilar];
}

class HardwareDetailError extends HardwareDetailState {
  final String message;

  const HardwareDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
