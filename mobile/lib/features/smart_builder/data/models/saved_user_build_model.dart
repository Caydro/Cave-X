import '../../../hardware_explorer/data/models/hardware_component_model.dart';
import '../../domain/entities/saved_user_build_entity.dart';

int? _toIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

int _toInt(dynamic v, {int fallback = 0}) => _toIntOrNull(v) ?? fallback;

class SavedBuildItemModel extends SavedBuildItemEntity {
  const SavedBuildItemModel({
    super.id,
    required super.slot,
    required super.componentId,
    super.quantity,
    super.component,
  });

  factory SavedBuildItemModel.fromJson(Map<String, dynamic> json) {
    final slot = (json['slot'] ?? '').toString();
    final componentJson = json['component'] is Map
        ? Map<String, dynamic>.from(json['component'] as Map)
        : null;

    return SavedBuildItemModel(
      id: _toIntOrNull(json['id']),
      slot: slot,
      componentId: _toInt(json['component_id']),
      quantity: _toInt(json['quantity'], fallback: 1),
      component: componentJson != null
          ? HardwareComponentModel.fromJson(
              componentJson,
              fallbackTypeCode: slot,
            )
          : null,
    );
  }
}

class SavedUserBuildModel extends SavedUserBuildEntity {
  const SavedUserBuildModel({
    required super.id,
    required super.name,
    super.kind,
    super.shareToken,
    super.isPublic,
    super.items,
    super.createdAt,
    super.updatedAt,
  });

  factory SavedUserBuildModel.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] is List ? json['items'] as List : const [];
    return SavedUserBuildModel(
      id: _toInt(json['id']),
      name: (json['name'] ?? 'Untitled Build').toString(),
      kind: (json['kind'] ?? 'custom_desktop').toString(),
      shareToken: json['share_token']?.toString(),
      isPublic: json['is_public'] == true || json['is_public'] == 1,
      items: itemsRaw
          .whereType<Map>()
          .map((e) => SavedBuildItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}
