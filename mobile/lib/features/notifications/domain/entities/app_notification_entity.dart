import 'package:equatable/equatable.dart';

class AppNotificationEntity extends Equatable {
  final String id;
  final String type;
  final String title;
  final String body;
  final String icon;
  final String? actionUrl;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  const AppNotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.icon,
    this.actionUrl,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        body,
        icon,
        actionUrl,
        isRead,
        readAt,
        createdAt,
      ];
}
