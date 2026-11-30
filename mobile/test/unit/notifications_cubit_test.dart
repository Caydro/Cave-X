import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/notifications/domain/entities/app_notification_entity.dart';
import 'package:cave_x/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:cave_x/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:cave_x/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationsRepository extends Mock implements NotificationsRepository {}

void main() {
  late MockNotificationsRepository mockRepository;
  late NotificationsCubit notificationsCubit;

  final tNotification = AppNotificationEntity(
    id: 'notif-1',
    type: 'order_status',
    title: 'Order Confirmed',
    body: 'Your order CVX-20261130-1001 is confirmed.',
    icon: 'check_circle',
    actionUrl: '/orders/CVX-20261130-1001',
    isRead: false,
    createdAt: DateTime.now(),
  );

  setUp(() {
    mockRepository = MockNotificationsRepository();
    notificationsCubit = NotificationsCubit(repository: mockRepository);
  });

  tearDown(() {
    notificationsCubit.close();
  });

  test('initial state should be NotificationsInitial', () {
    expect(notificationsCubit.state, equals(const NotificationsInitial()));
    expect(notificationsCubit.unreadCount, equals(0));
  });

  group('fetchNotifications', () {
    blocTest<NotificationsCubit, NotificationsState>(
      'emits [NotificationsLoading, NotificationsLoaded] when fetchNotifications succeeds',
      build: () {
        when(() => mockRepository.getNotifications()).thenAnswer(
          (_) async => (notifications: [tNotification], unreadCount: 1),
        );
        return notificationsCubit;
      },
      act: (cubit) => cubit.fetchNotifications(),
      expect: () => [
        const NotificationsLoading(),
        NotificationsLoaded(
          notifications: [tNotification],
          unreadCount: 1,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.getNotifications()).called(1);
      },
    );

    blocTest<NotificationsCubit, NotificationsState>(
      'emits [NotificationsLoading, NotificationsError] on ServerException',
      build: () {
        when(() => mockRepository.getNotifications()).thenThrow(
          const ServerException(message: 'Server error retrieving notifications'),
        );
        return notificationsCubit;
      },
      act: (cubit) => cubit.fetchNotifications(),
      expect: () => [
        const NotificationsLoading(),
        const NotificationsError(message: 'Server error retrieving notifications'),
      ],
    );
  });

  group('markAsRead & markAllAsRead', () {
    blocTest<NotificationsCubit, NotificationsState>(
      'updates unread count when markAsRead is called on loaded state',
      build: () {
        when(() => mockRepository.markAsRead('notif-1')).thenAnswer((_) async => 0);
        return notificationsCubit;
      },
      seed: () => NotificationsLoaded(
        notifications: [tNotification],
        unreadCount: 1,
      ),
      act: (cubit) => cubit.markAsRead('notif-1'),
      expect: () => [
        NotificationsLoaded(
          notifications: [tNotification],
          unreadCount: 0,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.markAsRead('notif-1')).called(1);
      },
    );

    blocTest<NotificationsCubit, NotificationsState>(
      'clears unread count to 0 when markAllAsRead is called on loaded state',
      build: () {
        when(() => mockRepository.markAllAsRead()).thenAnswer((_) async => {});
        return notificationsCubit;
      },
      seed: () => NotificationsLoaded(
        notifications: [tNotification],
        unreadCount: 3,
      ),
      act: (cubit) => cubit.markAllAsRead(),
      expect: () => [
        NotificationsLoaded(
          notifications: [tNotification],
          unreadCount: 0,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.markAllAsRead()).called(1);
      },
    );
  });
}
