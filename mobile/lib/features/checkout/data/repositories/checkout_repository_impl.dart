import '../../domain/entities/address_entity.dart';
import '../../domain/entities/checkout_summary_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_remote_datasource.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final CheckoutRemoteDataSource remoteDataSource;

  CheckoutRepositoryImpl({required this.remoteDataSource});

  @override
  Future<CheckoutSummaryEntity> getCheckoutSummary() async {
    return await remoteDataSource.getCheckoutSummary();
  }

  @override
  Future<List<AddressEntity>> getAddresses() async {
    return await remoteDataSource.getAddresses();
  }

  @override
  Future<AddressEntity> saveAddress({
    required String recipientName,
    required String phone,
    required String streetAddress,
    String? buildingNo,
    String? floorNo,
    String? apartmentNo,
    required String city,
    required String stateGovernorate,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    return await remoteDataSource.saveAddress(
      recipientName: recipientName,
      phone: phone,
      streetAddress: streetAddress,
      buildingNo: buildingNo,
      floorNo: floorNo,
      apartmentNo: apartmentNo,
      city: city,
      stateGovernorate: stateGovernorate,
      postalCode: postalCode,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
    );
  }

  @override
  Future<AddressEntity> updateAddress({
    required int addressId,
    required String recipientName,
    required String phone,
    required String streetAddress,
    String? buildingNo,
    String? floorNo,
    String? apartmentNo,
    required String city,
    required String stateGovernorate,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) async {
    return await remoteDataSource.updateAddress(
      addressId: addressId,
      recipientName: recipientName,
      phone: phone,
      streetAddress: streetAddress,
      buildingNo: buildingNo,
      floorNo: floorNo,
      apartmentNo: apartmentNo,
      city: city,
      stateGovernorate: stateGovernorate,
      postalCode: postalCode,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
    );
  }

  @override
  Future<void> setDefaultAddress(int addressId) async {
    await remoteDataSource.setDefaultAddress(addressId);
  }

  @override
  Future<void> deleteAddress(int addressId) async {
    await remoteDataSource.deleteAddress(addressId);
  }

  @override
  Future<OrderEntity> processCheckout({
    required int addressId,
    required String deliveryMethod,
    required String paymentMethod,
    String? notes,
    Map<String, dynamic>? paymentPayload,
    String? idempotencyKey,
  }) async {
    return await remoteDataSource.processCheckout(
      addressId: addressId,
      deliveryMethod: deliveryMethod,
      paymentMethod: paymentMethod,
      notes: notes,
      paymentPayload: paymentPayload,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<List<OrderEntity>> getOrders() async {
    return await remoteDataSource.getOrders();
  }

  @override
  Future<OrderEntity> getOrderDetail(String identifier) async {
    return await remoteDataSource.getOrderDetail(identifier);
  }
}
