import 'package:equatable/equatable.dart';
import '../../../hardware_explorer/domain/entities/hardware_component_entity.dart';

class SavedBuildItemEntity extends Equatable {
  final int? id;
  final String slot;
  final int componentId;
  final int quantity;
  final HardwareComponentEntity? component;

  const SavedBuildItemEntity({
    this.id,
    required this.slot,
    required this.componentId,
    this.quantity = 1,
    this.component,
  });

  @override
  List<Object?> get props => [id, slot, componentId, quantity, component];
}

class SavedUserBuildEntity extends Equatable {
  final int id;
  final String name;
  final String kind; // custom_desktop | my_pc | laptop
  final String? shareToken;
  final bool isPublic;
  final List<SavedBuildItemEntity> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SavedUserBuildEntity({
    required this.id,
    required this.name,
    this.kind = 'custom_desktop',
    this.shareToken,
    this.isPublic = false,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });

  List<int> get componentIds => items.map((e) => e.componentId).toList();

  @override
  List<Object?> get props => [
        id,
        name,
        kind,
        shareToken,
        isPublic,
        items,
        createdAt,
        updatedAt,
      ];
}
