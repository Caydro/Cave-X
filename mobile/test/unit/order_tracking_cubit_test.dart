import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/checkout/domain/entities/order_entity.dart';
import 'package:cave_x/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:cave_x/features/checkout/presentation/cubit/order_tracking_cubit.dart';
import 'package:cave_x/features/checkout/presentation/cubit/order_tracking_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

void main() {
  late MockCheckoutRepository mockRepository;
  late OrderTrackingCubit orderTrackingCubit;

  final tOrder = OrderEntity(
    id: 10,
    uuid: 'order-uuid-1',
    orderNumber: 'CVX-20261130-1122',
    status: 'confirmed',
    paymentStatus: 'unpaid',
    deliveryMethod: 'standard',
    subtotalPiastres: 1000000,
    taxPiastres: 140000,
    shippingFeePiastres: 0,
    discountPiastres: 0,
    totalPiastres: 1140000,
    currency: 'EGP',
    createdAt: DateTime.now(),
  );

  setUp(() {
    mockRepository = MockCheckoutRepository();
    orderTrackingCubit = OrderTrackingCubit(repository: mockRepository);
  });

  tearDown(() {
    orderTrackingCubit.close();
  });

  test('initial state should be OrderTrackingInitial', () {
    expect(orderTrackingCubit.state, equals(const OrderTrackingInitial()));
  });

  group('fetchUserOrders', () {
    blocTest<OrderTrackingCubit, OrderTrackingState>(
      'emits [OrderTrackingLoading, OrderListLoaded] when orders fetched successfully',
      build: () {
        when(() => mockRepository.getOrders()).thenAnswer((_) async => [tOrder]);
        return orderTrackingCubit;
      },
      act: (cubit) => cubit.fetchUserOrders(),
      expect: () => [
        const OrderTrackingLoading(),
        OrderListLoaded(orders: [tOrder]),
      ],
      verify: (_) {
        verify(() => mockRepository.getOrders()).called(1);
      },
    );

    blocTest<OrderTrackingCubit, OrderTrackingState>(
      'emits [OrderTrackingLoading, OrderTrackingError] on ServerException',
      build: () {
        when(() => mockRepository.getOrders()).thenThrow(
          const ServerException(message: 'Failed to retrieve order history.'),
        );
        return orderTrackingCubit;
      },
      act: (cubit) => cubit.fetchUserOrders(),
      expect: () => [
        const OrderTrackingLoading(),
        const OrderTrackingError(message: 'Failed to retrieve order history.'),
      ],
    );
  });

  group('fetchOrderDetail', () {
    blocTest<OrderTrackingCubit, OrderTrackingState>(
      'emits [OrderTrackingLoading, OrderDetailLoaded] when order detail fetched successfully',
      build: () {
        when(() => mockRepository.getOrderDetail('CVX-20261130-1122'))
            .thenAnswer((_) async => tOrder);
        return orderTrackingCubit;
      },
      act: (cubit) => cubit.fetchOrderDetail('CVX-20261130-1122'),
      expect: () => [
        const OrderTrackingLoading(),
        OrderDetailLoaded(order: tOrder),
      ],
      verify: (_) {
        verify(() => mockRepository.getOrderDetail('CVX-20261130-1122')).called(1);
      },
    );

    blocTest<OrderTrackingCubit, OrderTrackingState>(
      'emits [OrderTrackingLoading, OrderTrackingError] when order not found',
      build: () {
        when(() => mockRepository.getOrderDetail('INVALID'))
            .thenThrow(const ServerException(message: 'Order not found.'));
        return orderTrackingCubit;
      },
      act: (cubit) => cubit.fetchOrderDetail('INVALID'),
      expect: () => [
        const OrderTrackingLoading(),
        const OrderTrackingError(message: 'Order not found.'),
      ],
    );
  });
}
