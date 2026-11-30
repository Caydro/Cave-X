import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/failures.dart';
import 'package:cave_x/features/auth/domain/entities/user_entity.dart';
import 'package:cave_x/features/auth/domain/repositories/auth_repository.dart';
import 'package:cave_x/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cave_x/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;
  late AuthCubit authCubit;

  const tUser = UserEntity(
    id: 1,
    name: 'Omar Tarek',
    email: 'omar@cavex.store',
    phone: '+201012345678',
    status: 'active',
    isPhoneVerified: true,
    roles: ['customer'],
  );

  setUp(() {
    mockRepository = MockAuthRepository();
    authCubit = AuthCubit(repository: mockRepository);
  });

  tearDown(() {
    authCubit.close();
  });

  group('AuthCubit Tests', () {
    test('initial state is AuthInitial', () {
      expect(authCubit.state, equals(AuthInitial()));
    });

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, Authenticated] when checkAuthStatus succeeds',
      build: () {
        when(() => mockRepository.checkAuthStatus())
            .thenAnswer((_) async => tUser);
        return authCubit;
      },
      act: (cubit) => cubit.checkAuthStatus(),
      expect: () => [
        AuthLoading(),
        const Authenticated(tUser),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, Unauthenticated] when checkAuthStatus returns null',
      build: () {
        when(() => mockRepository.checkAuthStatus())
            .thenAnswer((_) async => null);
        return authCubit;
      },
      act: (cubit) => cubit.checkAuthStatus(),
      expect: () => [
        AuthLoading(),
        Unauthenticated(),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, Authenticated] when login succeeds',
      build: () {
        when(() => mockRepository.login(
              login: 'omar@cavex.store',
              password: 'Password123',
            )).thenAnswer((_) async => tUser);
        return authCubit;
      },
      act: (cubit) => cubit.login(
        login: 'omar@cavex.store',
        password: 'Password123',
      ),
      expect: () => [
        AuthLoading(),
        const Authenticated(tUser),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, AuthError] when login fails',
      build: () {
        when(() => mockRepository.login(
              login: 'omar@cavex.store',
              password: 'WrongPassword',
            )).thenThrow(const ServerFailure('Invalid credentials provided.', 422));
        return authCubit;
      },
      act: (cubit) => cubit.login(
        login: 'omar@cavex.store',
        password: 'WrongPassword',
      ),
      expect: () => [
        AuthLoading(),
        const AuthError('Invalid credentials provided.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, Unauthenticated] when logout succeeds',
      build: () {
        when(() => mockRepository.logout()).thenAnswer((_) async {});
        return authCubit;
      },
      act: (cubit) => cubit.logout(),
      expect: () => [
        AuthLoading(),
        Unauthenticated(),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthLoading, Unauthenticated] when deleteAccount succeeds',
      build: () {
        when(() => mockRepository.deleteAccount()).thenAnswer((_) async {});
        return authCubit;
      },
      act: (cubit) => cubit.deleteAccount(),
      expect: () => [
        AuthLoading(),
        Unauthenticated(),
      ],
    );
  });
}
