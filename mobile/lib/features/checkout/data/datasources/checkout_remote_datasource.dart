import '../../../../core/network/api_client.dart';
import '../models/address_model.dart';
import '../models/checkout_summary_model.dart';
import '../models/order_model.dart';

abstract class CheckoutRemoteDataSource {
  Future<CheckoutSummaryModel> getCheckoutSummary();
  Future<List<AddressModel>> getAddresses();
  Future<AddressModel> saveAddress({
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
  Future<AddressModel> updateAddress({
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
  Future<OrderModel> processCheckout({
    required int addressId,
    required String deliveryMethod,
    required String paymentMethod,
    String? notes,
    Map<String, dynamic>? paymentPayload,
    String? idempotencyKey,
  });
  Future<List<OrderModel>> getOrders();
  Future<OrderModel> getOrderDetail(String identifier);
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final ApiClient client;

  CheckoutRemoteDataSourceImpl({required this.client});

  @override
  Future<CheckoutSummaryModel> getCheckoutSummary() async {
    final response = await client.get('/checkout/summary');
    final data = response.data as Map<String, dynamic>;
    return CheckoutSummaryModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<AddressModel>> getAddresses() async {
    final response = await client.get('/addresses');
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((a) => AddressModel.fromJson(a as Map<String, dynamic>)).toList();
  }

  @override
  Future<AddressModel> saveAddress({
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
    final response = await client.post(
      '/addresses',
      data: {
        'recipient_name': recipientName,
        'phone': phone,
        'street_address': streetAddress,
        if (buildingNo != null) 'building_no': buildingNo,
        if (floorNo != null) 'floor_no': floorNo,
        if (apartmentNo != null) 'apartment_no': apartmentNo,
        'city': city,
        'state_governorate': stateGovernorate,
        if (postalCode != null) 'postal_code': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'is_default': isDefault,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return AddressModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<AddressModel> updateAddress({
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
    final response = await client.put(
      '/addresses/$addressId',
      data: {
        'recipient_name': recipientName,
        'phone': phone,
        'street_address': streetAddress,
        if (buildingNo != null) 'building_no': buildingNo,
        if (floorNo != null) 'floor_no': floorNo,
        if (apartmentNo != null) 'apartment_no': apartmentNo,
        'city': city,
        'state_governorate': stateGovernorate,
        if (postalCode != null) 'postal_code': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (isDefault != null) 'is_default': isDefault,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return AddressModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> setDefaultAddress(int addressId) async {
    await client.patch('/addresses/$addressId/default');
  }

  @override
  Future<void> deleteAddress(int addressId) async {
    await client.delete('/addresses/$addressId');
  }

  @override
  Future<OrderModel> processCheckout({
    required int addressId,
    required String deliveryMethod,
    required String paymentMethod,
    String? notes,
    Map<String, dynamic>? paymentPayload,
    String? idempotencyKey,
  }) async {
    final response = await client.post(
      '/checkout/process',
      data: {
        'address_id': addressId,
        'delivery_method': deliveryMethod,
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
        if (paymentPayload != null) 'payment_payload': paymentPayload,
      },
      idempotencyKey: idempotencyKey,
    );
    final data = response.data as Map<String, dynamic>;
    return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final response = await client.get('/orders');
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((o) => OrderModel.fromJson(o as Map<String, dynamic>)).toList();
  }

  @override
  Future<OrderModel> getOrderDetail(String identifier) async {
    final response = await client.get('/orders/$identifier');
    final data = response.data as Map<String, dynamic>;
    return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
