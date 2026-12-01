import 'package:equatable/equatable.dart';

class SafeSpotEntity extends Equatable {
  final int id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String type;
  final Map<String, dynamic>? openingHours;
  final bool isActive;

  const SafeSpotEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.type,
    this.openingHours,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        lat,
        lng,
        type,
        openingHours,
        isActive,
      ];
}
