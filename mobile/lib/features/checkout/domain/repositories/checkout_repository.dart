import '../entities/address_entity.dart';
import '../entities/checkout_summary_entity.dart';
import '../entities/order_entity.dart';

abstract class CheckoutRepository {
  Future<CheckoutSummaryEntity> getCheckoutSummary();
  Future<List<AddressEntity>> getAddresses();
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
  });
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
  });
  Future<void> setDefaultAddress(int addressId);
  Future<void> deleteAddress(int addressId);
  Future<OrderEntity> processCheckout({
    required int addressId,
    required String deliveryMethod,
    required String paymentMethod,
    String? notes,
    Map<String, dynamic>? paymentPayload,
    String? idempotencyKey,
  });
  Future<List<OrderEntity>> getOrders();
  Future<OrderEntity> getOrderDetail(String identifier);
}
