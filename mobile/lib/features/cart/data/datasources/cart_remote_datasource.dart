import 'dart:math';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<CartModel> getCart();
  Future<CartModel> addItem({
    required int productId,
    int? variantId,
    required int quantity,
  });
  Future<CartModel> updateItemQuantity({
    required int itemId,
    required int quantity,
  });
  Future<CartModel> removeItem({required int itemId});
  Future<CartModel> clearCart();
  Future<CartModel> mergeGuestCart(String guestId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final ApiClient client;
  final SecureStorageService secureStorage;

  CartRemoteDataSourceImpl({
    required this.client,
    required this.secureStorage,
  });

  Future<void> _ensureGuestId() async {
    final token = await secureStorage.getAuthToken();
    if (token == null || token.isEmpty) {
      final guestId = await secureStorage.getGuestId();
      if (guestId == null || guestId.isEmpty) {
        final randomPart = Random().nextInt(999999).toString().padLeft(6, '0');
        final newGuestId = 'guest_${DateTime.now().millisecondsSinceEpoch}_$randomPart';
        await secureStorage.saveGuestId(newGuestId);
      }
    }
  }

  @override
  Future<CartModel> getCart() async {
    await _ensureGuestId();
    final response = await client.get('/v1/cart');
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CartModel> addItem({
    required int productId,
    int? variantId,
    required int quantity,
  }) async {
    await _ensureGuestId();
    final response = await client.post(
      '/v1/cart/items',
      data: {
        'product_id': productId,
        if (variantId != null) 'variant_id': variantId,
        'quantity': quantity,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CartModel> updateItemQuantity({
    required int itemId,
    required int quantity,
  }) async {
    final response = await client.patch(
      '/v1/cart/items/$itemId',
      data: {'quantity': quantity},
    );
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CartModel> removeItem({required int itemId}) async {
    final response = await client.delete('/v1/cart/items/$itemId');
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CartModel> clearCart() async {
    final response = await client.delete('/v1/cart');
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CartModel> mergeGuestCart(String guestId) async {
    final response = await client.post(
      '/v1/cart/merge',
      data: {'guest_id': guestId},
    );
    final data = response.data as Map<String, dynamic>;
    return CartModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
