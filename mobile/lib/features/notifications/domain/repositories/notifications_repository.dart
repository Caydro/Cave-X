import '../entities/app_notification_entity.dart';

abstract class NotificationsRepository {
  Future<({List<AppNotificationEntity> notifications, int unreadCount})> getNotifications();
  Future<int> markAsRead(String id);
  Future<void> markAllAsRead();
}
