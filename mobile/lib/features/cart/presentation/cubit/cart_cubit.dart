import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository repository;

  CartCubit({required this.repository}) : super(const CartInitial());

  @override
  void emit(CartState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  CartEntity? get currentCart {
    if (state is CartLoaded) {
      return (state as CartLoaded).cart;
    } else if (state is CartLoading) {
      return (state as CartLoading).previousCart;
    } else if (state is CartError) {
      return (state as CartError).previousCart;
    }
    return null;
  }

  int get totalItemCount => currentCart?.itemsCount ?? 0;

  Future<void> loadCart() async {
    final prev = currentCart;
    emit(CartLoading(previousCart: prev));
    try {
      final cart = await repository.getCart();
      emit(CartLoaded(cart: cart));
    } on ServerException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } on NetworkException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } catch (e) {
      emit(CartError(message: 'Failed to load cart. Please try again.', previousCart: prev));
    }
  }

  Future<void> addToCart({
    required int productId,
    int? variantId,
    int quantity = 1,
  }) async {
    final prev = currentCart;
    emit(CartLoading(previousCart: prev));
    try {
      final cart = await repository.addItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );
      emit(CartLoaded(cart: cart, message: 'Item added to cart'));
    } on ServerException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } on NetworkException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } catch (e) {
      emit(CartError(message: 'Could not add item to cart.', previousCart: prev));
    }
  }

  Future<void> updateQuantity({
    required int itemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeItem(itemId: itemId);
      return;
    }

    final prev = currentCart;
    emit(CartLoading(previousCart: prev));
    try {
      final cart = await repository.updateItemQuantity(
        itemId: itemId,
        quantity: quantity,
      );
      emit(CartLoaded(cart: cart));
    } on ServerException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } on NetworkException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } catch (e) {
      emit(CartError(message: 'Could not update item quantity.', previousCart: prev));
    }
  }

  Future<void> removeItem({required int itemId}) async {
    final prev = currentCart;
    emit(CartLoading(previousCart: prev));
    try {
      final cart = await repository.removeItem(itemId: itemId);
      emit(CartLoaded(cart: cart, message: 'Item removed from cart'));
    } on ServerException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } on NetworkException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } catch (e) {
      emit(CartError(message: 'Could not remove item from cart.', previousCart: prev));
    }
  }

  Future<void> clearCart() async {
    final prev = currentCart;
    emit(CartLoading(previousCart: prev));
    try {
      final cart = await repository.clearCart();
      emit(CartLoaded(cart: cart, message: 'Cart cleared'));
    } on ServerException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } on NetworkException catch (e) {
      emit(CartError(message: e.message, previousCart: prev));
    } catch (e) {
      emit(CartError(message: 'Could not clear cart.', previousCart: prev));
    }
  }

  Future<void> mergeGuestCart(String guestId) async {
    try {
      final cart = await repository.mergeGuestCart(guestId);
      emit(CartLoaded(cart: cart));
    } catch (_) {
      // Background merge failure can fail silently or fallback to fresh load
      await loadCart();
    }
  }
}
