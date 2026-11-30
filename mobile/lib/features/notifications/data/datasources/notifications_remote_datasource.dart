import '../../../../core/network/api_client.dart';
import '../models/app_notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<({List<AppNotificationModel> notifications, int unreadCount})> getNotifications();
  Future<int> markAsRead(String id);
  Future<void> markAllAsRead();
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final ApiClient client;

  NotificationsRemoteDataSourceImpl({required this.client});

  @override
  Future<({List<AppNotificationModel> notifications, int unreadCount})> getNotifications() async {
    final response = await client.get('/v1/notifications');
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>? ?? [];
    final unreadCount = data['meta']?['unread_count'] as int? ?? 0;

    final notifications = list
        .map((n) => AppNotificationModel.fromJson(n as Map<String, dynamic>))
        .toList();

    return (notifications: notifications, unreadCount: unreadCount);
  }

  @override
  Future<int> markAsRead(String id) async {
    final response = await client.patch('/v1/notifications/$id/read');
    final data = response.data as Map<String, dynamic>;
    return data['data']?['unread_count'] as int? ?? 0;
  }

  @override
  Future<void> markAllAsRead() async {
    await client.patch('/v1/notifications/read-all');
  }
}
