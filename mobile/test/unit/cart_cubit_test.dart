import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/cart/domain/entities/cart_entity.dart';
import 'package:cave_x/features/cart/domain/entities/cart_item_entity.dart';
import 'package:cave_x/features/cart/domain/repositories/cart_repository.dart';
import 'package:cave_x/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:cave_x/features/cart/presentation/cubit/cart_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository mockRepository;
  late CartCubit cartCubit;

  const tCartItem = CartItemEntity(
    id: 1,
    productId: 10,
    nameEn: 'AMD Ryzen 7 7800X3D',
    nameAr: 'رايزن 7 7800X3D',
    brandName: 'AMD',
    slug: 'amd-ryzen-7-7800x3d',
    sku: 'CPU-7800X3D',
    unitPricePiastres: 1850000,
    originalPricePiastres: 1850000,
    quantity: 1,
    totalPricePiastres: 1850000,
    availableStock: 5,
    isInStock: true,
  );

  const tCart = CartEntity(
    cartId: 1,
    cartUuid: 'cart-uuid-1',
    currency: 'EGP',
    taxRatePercent: 14,
    subtotalPiastres: 1850000,
    discountPiastres: 0,
    taxPiastres: 259000,
    shippingFeePiastres: 0,
    totalPiastres: 2109000,
    itemsCount: 1,
    freeShippingThresholdPiastres: 100000,
    items: [tCartItem],
  );

  setUp(() {
    mockRepository = MockCartRepository();
    cartCubit = CartCubit(repository: mockRepository);
  });

  tearDown(() {
    cartCubit.close();
  });

  group('CartCubit Unit Tests', () {
    test('initial state is CartInitial', () {
      expect(cartCubit.state, equals(const CartInitial()));
    });

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartLoaded] when loadCart succeeds',
      build: () {
        when(() => mockRepository.getCart()).thenAnswer((_) async => tCart);
        return cartCubit;
      },
      act: (cubit) => cubit.loadCart(),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartLoaded(cart: tCart),
      ],
      verify: (_) {
        verify(() => mockRepository.getCart()).called(1);
      },
    );

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartError] when loadCart throws ServerException',
      build: () {
        when(() => mockRepository.getCart())
            .thenThrow(const ServerException(message: 'Failed to retrieve cart'));
        return cartCubit;
      },
      act: (cubit) => cubit.loadCart(),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartError(message: 'Failed to retrieve cart', previousCart: null),
      ],
    );

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartLoaded] when addToCart succeeds',
      build: () {
        when(() => mockRepository.addItem(
              productId: 10,
              variantId: null,
              quantity: 1,
            )).thenAnswer((_) async => tCart);
        return cartCubit;
      },
      act: (cubit) => cubit.addToCart(productId: 10, quantity: 1),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartLoaded(cart: tCart, message: 'Item added to cart'),
      ],
    );

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartLoaded] when updateQuantity succeeds',
      build: () {
        when(() => mockRepository.updateItemQuantity(
              itemId: 1,
              quantity: 2,
            )).thenAnswer((_) async => tCart);
        return cartCubit;
      },
      act: (cubit) => cubit.updateQuantity(itemId: 1, quantity: 2),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartLoaded(cart: tCart),
      ],
    );

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartLoaded] when removeItem succeeds',
      build: () {
        when(() => mockRepository.removeItem(itemId: 1)).thenAnswer((_) async => tCart);
        return cartCubit;
      },
      act: (cubit) => cubit.removeItem(itemId: 1),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartLoaded(cart: tCart, message: 'Item removed from cart'),
      ],
    );

    blocTest<CartCubit, CartState>(
      'emits [CartLoading, CartLoaded] when clearCart succeeds',
      build: () {
        when(() => mockRepository.clearCart()).thenAnswer((_) async => tCart);
        return cartCubit;
      },
      act: (cubit) => cubit.clearCart(),
      expect: () => [
        const CartLoading(previousCart: null),
        const CartLoaded(cart: tCart, message: 'Cart cleared'),
      ],
    );
  });
}
