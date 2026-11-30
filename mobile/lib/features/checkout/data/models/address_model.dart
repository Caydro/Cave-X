import '../../domain/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    required super.id,
    required super.uuid,
    required super.recipientName,
    required super.phone,
    required super.streetAddress,
    super.buildingNo,
    super.floorNo,
    super.apartmentNo,
    required super.city,
    required super.stateGovernorate,
    super.postalCode,
    super.latitude,
    super.longitude,
    super.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid'] as String? ?? '',
      recipientName: json['recipient_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      streetAddress: json['street_address'] as String? ?? '',
      buildingNo: json['building_no'] as String?,
      floorNo: json['floor_no'] as String?,
      apartmentNo: json['apartment_no'] as String?,
      city: json['city'] as String? ?? '',
      stateGovernorate: json['state_governorate'] as String? ?? '',
      postalCode: json['postal_code'] as String?,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipient_name': recipientName,
      'phone': phone,
      'street_address': streetAddress,
      'building_no': buildingNo,
      'floor_no': floorNo,
      'apartment_no': apartmentNo,
      'city': city,
      'state_governorate': stateGovernorate,
      'postal_code': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault,
    };
  }
}
