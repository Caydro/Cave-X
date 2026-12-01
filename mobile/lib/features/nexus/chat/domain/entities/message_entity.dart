import 'package:equatable/equatable.dart';

enum MessageType {
  text('text'),
  image('image'),
  offer('offer'),
  locationProposal('location_proposal'),
  system('system');

  final String value;
  const MessageType(this.value);

  static MessageType fromString(String? value) {
    return MessageType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MessageType.text,
    );
  }
}

enum MessageDeliveryStatus {
  sending,
  sent,
  read,
  failed,
}

class MessageEntity extends Equatable {
  final int id;
  final int conversationId;
  final int senderId;
  final MessageType type;
  final String body;
  final String? clientUuid;
  final Map<String, dynamic>? metadata;
  final List<String> flags;
  final DateTime? readAt;
  final DateTime createdAt;
  final MessageDeliveryStatus deliveryStatus;

  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.type = MessageType.text,
    required this.body,
    this.clientUuid,
    this.metadata,
    this.flags = const [],
    this.readAt,
    required this.createdAt,
    this.deliveryStatus = MessageDeliveryStatus.sent,
  });

  bool get hasScamWarning => flags.isNotEmpty;
  bool get isRead => readAt != null || deliveryStatus == MessageDeliveryStatus.read;
  bool get isFailed => deliveryStatus == MessageDeliveryStatus.failed;
  bool get isSending => deliveryStatus == MessageDeliveryStatus.sending;

  MessageEntity copyWith({
    int? id,
    int? conversationId,
    int? senderId,
    MessageType? type,
    String? body,
    String? clientUuid,
    Map<String, dynamic>? metadata,
    List<String>? flags,
    DateTime? readAt,
    DateTime? createdAt,
    MessageDeliveryStatus? deliveryStatus,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      body: body ?? this.body,
      clientUuid: clientUuid ?? this.clientUuid,
      metadata: metadata ?? this.metadata,
      flags: flags ?? this.flags,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        conversationId,
        senderId,
        type,
        body,
        clientUuid,
        metadata,
        flags,
        readAt,
        createdAt,
        deliveryStatus,
      ];
}

class MessagesPageEntity extends Equatable {
  final List<MessageEntity> messages;
  final bool hasMore;

  const MessagesPageEntity({
    required this.messages,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [messages, hasMore];
}
