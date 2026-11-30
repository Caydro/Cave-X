import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/checkout/domain/entities/address_entity.dart';
import 'package:cave_x/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:cave_x/features/checkout/presentation/cubit/address_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

void main() {
  late MockCheckoutRepository mockRepository;
  late AddressCubit addressCubit;

  const tAddress = AddressEntity(
    id: 1,
    uuid: 'addr-1',
    recipientName: 'Omar Hassan',
    phone: '+201012345678',
    streetAddress: '90th North Street',
    buildingNo: '42',
    floorNo: '3',
    apartmentNo: '12',
    city: 'New Cairo',
    stateGovernorate: 'Cairo',
    postalCode: '11835',
    latitude: 30.0270,
    longitude: 31.4913,
    isDefault: true,
  );

  setUp(() {
    mockRepository = MockCheckoutRepository();
    addressCubit = AddressCubit(repository: mockRepository);
  });

  tearDown(() {
    addressCubit.close();
  });

  test('initial state should be AddressInitial', () {
    expect(addressCubit.state, equals(AddressInitial()));
  });

  group('fetchAddresses', () {
    blocTest<AddressCubit, AddressState>(
      'emits [AddressLoading, AddressLoaded] when successful',
      build: () {
        when(() => mockRepository.getAddresses()).thenAnswer((_) async => [tAddress]);
        return addressCubit;
      },
      act: (cubit) => cubit.fetchAddresses(),
      expect: () => [
        isA<AddressLoading>(),
        isA<AddressLoaded>().having((s) => s.addresses.length, 'addresses length', 1),
      ],
    );

    blocTest<AddressCubit, AddressState>(
      'emits [AddressLoading, AddressError] on ServerException',
      build: () {
        when(() => mockRepository.getAddresses()).thenThrow(const ServerException(message: 'Database error'));
        return addressCubit;
      },
      act: (cubit) => cubit.fetchAddresses(),
      expect: () => [
        isA<AddressLoading>(),
        isA<AddressError>().having((s) => s.message, 'error message', 'Database error'),
      ],
    );
  });

  group('addAddress', () {
    blocTest<AddressCubit, AddressState>(
      'saves address and reloads address list with success message',
      build: () {
        when(() => mockRepository.saveAddress(
              recipientName: any(named: 'recipientName'),
              phone: any(named: 'phone'),
              streetAddress: any(named: 'streetAddress'),
              buildingNo: any(named: 'buildingNo'),
              floorNo: any(named: 'floorNo'),
              apartmentNo: any(named: 'apartmentNo'),
              city: any(named: 'city'),
              stateGovernorate: any(named: 'stateGovernorate'),
              postalCode: any(named: 'postalCode'),
              latitude: any(named: 'latitude'),
              longitude: any(named: 'longitude'),
              isDefault: any(named: 'isDefault'),
            )).thenAnswer((_) async => tAddress);
        when(() => mockRepository.getAddresses()).thenAnswer((_) async => [tAddress]);
        return addressCubit;
      },
      act: (cubit) => cubit.addAddress(
        recipientName: 'Omar Hassan',
        phone: '+201012345678',
        streetAddress: '90th North Street',
        city: 'New Cairo',
        stateGovernorate: 'Cairo',
        latitude: 30.0270,
        longitude: 31.4913,
      ),
      expect: () => [
        isA<AddressLoading>(),
        isA<AddressLoaded>()
            .having((s) => s.addresses.length, 'addresses', 1)
            .having((s) => s.successMessage, 'success message', 'Address saved successfully.'),
      ],
    );
  });

  group('deleteAddress', () {
    blocTest<AddressCubit, AddressState>(
      'deletes address and reloads addresses list',
      build: () {
        when(() => mockRepository.deleteAddress(1)).thenAnswer((_) async {});
        when(() => mockRepository.getAddresses()).thenAnswer((_) async => []);
        return addressCubit;
      },
      act: (cubit) => cubit.deleteAddress(1),
      expect: () => [
        isA<AddressLoaded>()
            .having((s) => s.addresses.isEmpty, 'empty list', true)
            .having((s) => s.successMessage, 'success message', 'Address removed.'),
      ],
    );
  });
}
