import '../entities/cart_entity.dart';

abstract class CartRepository {
  Future<CartEntity> getCart();
  Future<CartEntity> addItem({
    required int productId,
    int? variantId,
    required int quantity,
  });
  Future<CartEntity> updateItemQuantity({
    required int itemId,
    required int quantity,
  });
  Future<CartEntity> removeItem({required int itemId});
  Future<CartEntity> clearCart();
  Future<CartEntity> mergeGuestCart(String guestId);
}
