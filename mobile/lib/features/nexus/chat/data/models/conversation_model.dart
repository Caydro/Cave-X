import '../../domain/entities/conversation_entity.dart';
import 'message_model.dart';

class ChatParticipantModel extends ChatParticipantEntity {
  const ChatParticipantModel({
    required super.id,
    required super.name,
    super.avatarUrl,
  });

  factory ChatParticipantModel.fromJson(Map<String, dynamic> json) {
    return ChatParticipantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Nexus User',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class ChatListingSummaryModel extends ChatListingSummaryEntity {
  const ChatListingSummaryModel({
    required super.id,
    required super.title,
    required super.price,
    super.primaryImage,
    super.status,
  });

  factory ChatListingSummaryModel.fromJson(Map<String, dynamic> json) {
    final images = json['images'];
    String? primaryImage = json['primary_image'] as String?;
    if (primaryImage == null && images is List && images.isNotEmpty) {
      primaryImage = images.first.toString();
    }

    return ChatListingSummaryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'Listing',
      price: _parseDouble(json['price']),
      primaryImage: primaryImage,
      status: _extractEnumValue(json['status']) ?? 'active',
    );
  }

  static String? _extractEnumValue(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return raw;
    if (raw is Map && raw['value'] != null) return raw['value'].toString();
    return raw.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.id,
    required super.listingId,
    required super.buyerId,
    required super.sellerId,
    super.listing,
    super.buyer,
    super.seller,
    super.counterpart,
    super.lastMessage,
    super.unreadCount,
    super.lastMessageAt,
    required super.createdAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final listingJson = json['listing'];
    final buyerJson = json['buyer'];
    final sellerJson = json['seller'];
    final counterpartJson = json['counterpart'] ?? json['other_user'];
    final lastMsgJson = json['last_message'] ?? json['latest_message'];

    final listing = listingJson is Map<String, dynamic>
        ? ChatListingSummaryModel.fromJson(listingJson)
        : null;

    return ConversationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      listingId: (json['listing_id'] as num?)?.toInt() ?? listing?.id ?? 0,
      buyerId: (json['buyer_id'] as num?)?.toInt() ??
          (buyerJson is Map<String, dynamic>
              ? (buyerJson['id'] as num?)?.toInt() ?? 0
              : 0),
      sellerId: (json['seller_id'] as num?)?.toInt() ??
          (sellerJson is Map<String, dynamic>
              ? (sellerJson['id'] as num?)?.toInt() ?? 0
              : 0),
      listing: listing,
      buyer: buyerJson is Map<String, dynamic>
          ? ChatParticipantModel.fromJson(buyerJson)
          : null,
      seller: sellerJson is Map<String, dynamic>
          ? ChatParticipantModel.fromJson(sellerJson)
          : null,
      counterpart: counterpartJson is Map<String, dynamic>
          ? ChatParticipantModel.fromJson(counterpartJson)
          : null,
      lastMessage: lastMsgJson is Map<String, dynamic>
          ? MessageModel.fromJson(lastMsgJson)
          : null,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      lastMessageAt:
          DateTime.tryParse(json['last_message_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
