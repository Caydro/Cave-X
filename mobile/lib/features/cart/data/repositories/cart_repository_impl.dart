import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;

  CartRepositoryImpl({required this.remoteDataSource});

  @override
  Future<CartEntity> getCart() async {
    return await remoteDataSource.getCart();
  }

  @override
  Future<CartEntity> addItem({
    required int productId,
    int? variantId,
    required int quantity,
  }) async {
    return await remoteDataSource.addItem(
      productId: productId,
      variantId: variantId,
      quantity: quantity,
    );
  }

  @override
  Future<CartEntity> updateItemQuantity({
    required int itemId,
    required int quantity,
  }) async {
    return await remoteDataSource.updateItemQuantity(
      itemId: itemId,
      quantity: quantity,
    );
  }

  @override
  Future<CartEntity> removeItem({required int itemId}) async {
    return await remoteDataSource.removeItem(itemId: itemId);
  }

  @override
  Future<CartEntity> clearCart() async {
    return await remoteDataSource.clearCart();
  }

  @override
  Future<CartEntity> mergeGuestCart(String guestId) async {
    return await remoteDataSource.mergeGuestCart(guestId);
  }
}
