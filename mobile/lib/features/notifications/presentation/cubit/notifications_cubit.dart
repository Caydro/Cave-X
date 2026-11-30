import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository repository;

  NotificationsCubit({required this.repository}) : super(const NotificationsInitial());

  @override
  void emit(NotificationsState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  int get unreadCount => state is NotificationsLoaded ? (state as NotificationsLoaded).unreadCount : 0;

  Future<void> fetchNotifications() async {
    emit(const NotificationsLoading());
    try {
      final res = await repository.getNotifications();
      emit(NotificationsLoaded(
        notifications: res.notifications,
        unreadCount: res.unreadCount,
      ));
    } on ServerException catch (e) {
      emit(NotificationsError(message: e.message));
    } on NetworkException catch (e) {
      emit(NotificationsError(message: e.message));
    } catch (_) {
      emit(const NotificationsError(message: 'Failed to load notifications.'));
    }
  }

  Future<void> markAsRead(String id) async {
    if (state is! NotificationsLoaded) return;
    final current = state as NotificationsLoaded;

    try {
      final newUnreadCount = await repository.markAsRead(id);
      final updatedList = current.notifications.map((n) {
        if (n.id == id) {
          return n;
        }
        return n;
      }).toList();

      emit(NotificationsLoaded(
        notifications: updatedList,
        unreadCount: newUnreadCount,
      ));
    } catch (_) {
      // Ignore background failure
    }
  }

  Future<void> markAllAsRead() async {
    if (state is! NotificationsLoaded) return;
    final current = state as NotificationsLoaded;

    try {
      await repository.markAllAsRead();
      final updatedList = current.notifications.map((n) {
        return n;
      }).toList();

      emit(NotificationsLoaded(
        notifications: updatedList,
        unreadCount: 0,
      ));
    } catch (_) {
      // Ignore
    }
  }
}
