import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    super.type,
    required super.body,
    super.clientUuid,
    super.metadata,
    super.flags,
    super.readAt,
    required super.createdAt,
    super.deliveryStatus,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final readAt = DateTime.tryParse(json['read_at']?.toString() ?? '');
    final rawFlags = json['flags'];
    final List<String> flags;
    if (rawFlags is List) {
      flags = rawFlags.map((e) => e.toString()).toList();
    } else if (rawFlags is Map) {
      flags = rawFlags.entries
          .where((e) => e.value == true)
          .map((e) => e.key.toString())
          .toList();
    } else {
      flags = const [];
    }

    final rawMeta = json['metadata'];
    final metadata =
        rawMeta is Map<String, dynamic> ? rawMeta : null;

    return MessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      conversationId: (json['conversation_id'] as num?)?.toInt() ?? 0,
      senderId: (json['sender_id'] as num?)?.toInt() ?? 0,
      type: MessageType.fromString(_extractEnumValue(json['type'])),
      body: json['body']?.toString() ?? '',
      clientUuid: json['client_uuid']?.toString(),
      metadata: metadata,
      flags: flags,
      readAt: readAt,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      deliveryStatus: readAt != null
          ? MessageDeliveryStatus.read
          : MessageDeliveryStatus.sent,
    );
  }

  static String? _extractEnumValue(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return raw;
    if (raw is Map && raw['value'] != null) return raw['value'].toString();
    return raw.toString();
  }
}

class MessagesPageModel extends MessagesPageEntity {
  const MessagesPageModel({
    required super.messages,
    super.hasMore,
  });

  factory MessagesPageModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final list = rawData is List ? rawData : <dynamic>[];
    final meta = json['meta'] as Map<String, dynamic>? ?? json;

    final hasMore = meta['has_more'] as bool? ??
        (meta['next_cursor'] != null) ||
            ((meta['current_page'] as num?) != null &&
                (meta['last_page'] as num?) != null &&
                (meta['current_page'] as num) < (meta['last_page'] as num));

    return MessagesPageModel(
      messages: list
          .whereType<Map<String, dynamic>>()
          .map(MessageModel.fromJson)
          .toList(),
      hasMore: hasMore,
    );
  }
}
