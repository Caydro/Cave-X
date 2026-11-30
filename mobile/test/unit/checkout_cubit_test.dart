import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/checkout/domain/entities/address_entity.dart';
import 'package:cave_x/features/checkout/domain/entities/checkout_summary_entity.dart';
import 'package:cave_x/features/checkout/domain/entities/order_entity.dart';
import 'package:cave_x/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:cave_x/features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:cave_x/features/checkout/presentation/cubit/checkout_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

void main() {
  late MockCheckoutRepository mockRepository;
  late CheckoutCubit checkoutCubit;

  const tAddress = AddressEntity(
    id: 1,
    uuid: 'addr-1',
    recipientName: 'Kareem',
    phone: '+201012345678',
    streetAddress: 'Street 9',
    city: 'Maadi',
    stateGovernorate: 'Cairo',
    isDefault: true,
  );

  const tSummary = CheckoutSummaryEntity(
    addresses: [tAddress],
    defaultAddress: tAddress,
    deliveryMethods: [
      DeliveryMethodEntity(id: 'standard', nameEn: 'Standard', nameAr: 'قياسي', estDelivery: '2 days'),
    ],
    paymentMethods: [
      PaymentMethodEntity(id: 'cod', nameEn: 'COD', nameAr: 'دفع عند الاستلام', gateway: 'cod', icon: 'payments'),
      PaymentMethodEntity(id: 'card', nameEn: 'Card', nameAr: 'كارت', gateway: 'paymob', icon: 'credit_card'),
    ],
  );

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
    checkoutCubit = CheckoutCubit(repository: mockRepository);
  });

  tearDown(() {
    checkoutCubit.close();
  });

  group('CheckoutCubit Tests', () {
    test('initial state is CheckoutInitial', () {
      expect(checkoutCubit.state, equals(const CheckoutInitial()));
    });

    blocTest<CheckoutCubit, CheckoutState>(
      'emits [CheckoutLoading, CheckoutSummaryLoaded] when loadCheckoutSummary succeeds',
      build: () {
        when(() => mockRepository.getCheckoutSummary()).thenAnswer((_) async => tSummary);
        return checkoutCubit;
      },
      act: (cubit) => cubit.loadCheckoutSummary(),
      expect: () => [
        const CheckoutLoading(),
        const CheckoutSummaryLoaded(
          summary: tSummary,
          selectedAddress: tAddress,
          selectedDeliveryMethod: 'standard',
          selectedPaymentMethod: 'cod',
        ),
      ],
    );

    blocTest<CheckoutCubit, CheckoutState>(
      'emits [CheckoutLoading, CheckoutError] when loadCheckoutSummary fails',
      build: () {
        when(() => mockRepository.getCheckoutSummary())
            .thenThrow(const ServerException(message: 'Failed to load checkout summary'));
        return checkoutCubit;
      },
      act: (cubit) => cubit.loadCheckoutSummary(),
      expect: () => [
        const CheckoutLoading(),
        const CheckoutError(message: 'Failed to load checkout summary'),
      ],
    );

    blocTest<CheckoutCubit, CheckoutState>(
      'emits updated state on selectDeliveryMethod and selectPaymentMethod',
      build: () => checkoutCubit,
      seed: () => const CheckoutSummaryLoaded(
        summary: tSummary,
        selectedAddress: tAddress,
      ),
      act: (cubit) {
        cubit.selectDeliveryMethod('express');
        cubit.selectPaymentMethod('card');
      },
      expect: () => [
        const CheckoutSummaryLoaded(
          summary: tSummary,
          selectedAddress: tAddress,
          selectedDeliveryMethod: 'express',
          selectedPaymentMethod: 'cod',
        ),
        const CheckoutSummaryLoaded(
          summary: tSummary,
          selectedAddress: tAddress,
          selectedDeliveryMethod: 'express',
          selectedPaymentMethod: 'card',
        ),
      ],
    );

    blocTest<CheckoutCubit, CheckoutState>(
      'emits [CheckoutSummaryLoaded(isSubmitting: true), CheckoutSuccess] when placeOrder succeeds',
      build: () {
        when(() => mockRepository.processCheckout(
              addressId: any(named: 'addressId'),
              deliveryMethod: any(named: 'deliveryMethod'),
              paymentMethod: any(named: 'paymentMethod'),
              notes: any(named: 'notes'),
              paymentPayload: any(named: 'paymentPayload'),
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => tOrder);
        return checkoutCubit;
      },
      seed: () => const CheckoutSummaryLoaded(
        summary: tSummary,
        selectedAddress: tAddress,
        selectedDeliveryMethod: 'standard',
        selectedPaymentMethod: 'cod',
      ),
      act: (cubit) => cubit.placeOrder(),
      expect: () => [
        const CheckoutSummaryLoaded(
          summary: tSummary,
          selectedAddress: tAddress,
          selectedDeliveryMethod: 'standard',
          selectedPaymentMethod: 'cod',
          isSubmitting: true,
        ),
        CheckoutSuccess(order: tOrder),
      ],
    );
  });
}
