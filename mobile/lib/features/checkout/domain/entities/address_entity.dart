import 'package:equatable/equatable.dart';

class AddressEntity extends Equatable {
  final int id;
  final String uuid;
  final String recipientName;
  final String phone;
  final String streetAddress;
  final String? buildingNo;
  final String? floorNo;
  final String? apartmentNo;
  final String city;
  final String stateGovernorate;
  final String? postalCode;
  final bool isDefault;

  const AddressEntity({
    required this.id,
    required this.uuid,
    required this.recipientName,
    required this.phone,
    required this.streetAddress,
    this.buildingNo,
    this.floorNo,
    this.apartmentNo,
    required this.city,
    required this.stateGovernorate,
    this.postalCode,
    this.isDefault = false,
  });

  String get formattedAddress {
    final buffer = StringBuffer(streetAddress);
    if (buildingNo != null && buildingNo!.isNotEmpty) {
      buffer.write(', Bldg $buildingNo');
    }
    if (apartmentNo != null && apartmentNo!.isNotEmpty) {
      buffer.write(', Apt $apartmentNo');
    }
    buffer.write(', $city, $stateGovernorate');
    return buffer.toString();
  }

  @override
  List<Object?> get props => [
        id,
        uuid,
        recipientName,
        phone,
        streetAddress,
        buildingNo,
        floorNo,
        apartmentNo,
        city,
        stateGovernorate,
        postalCode,
        isDefault,
      ];
}
