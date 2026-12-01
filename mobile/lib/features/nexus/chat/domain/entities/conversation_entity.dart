import 'package:equatable/equatable.dart';
import 'message_entity.dart';

class ChatParticipantEntity extends Equatable {
  final int id;
  final String name;
  final String? avatarUrl;

  const ChatParticipantEntity({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [id, name, avatarUrl];
}

class ChatListingSummaryEntity extends Equatable {
  final int id;
  final String title;
  final double price;
  final String? primaryImage;
  final String status;

  const ChatListingSummaryEntity({
    required this.id,
    required this.title,
    required this.price,
    this.primaryImage,
    this.status = 'active',
  });

  @override
  List<Object?> get props => [id, title, price, primaryImage, status];
}

class ConversationEntity extends Equatable {
  final int id;
  final int listingId;
  final int buyerId;
  final int sellerId;
  final ChatListingSummaryEntity? listing;
  final ChatParticipantEntity? buyer;
  final ChatParticipantEntity? seller;
  final ChatParticipantEntity? counterpart;
  final MessageEntity? lastMessage;
  final int unreadCount;
  final DateTime? lastMessageAt;
  final DateTime createdAt;

  const ConversationEntity({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.sellerId,
    this.listing,
    this.buyer,
    this.seller,
    this.counterpart,
    this.lastMessage,
    this.unreadCount = 0,
    this.lastMessageAt,
    required this.createdAt,
  });

  /// Returns the other participant in the conversation for [currentUserId].
  ChatParticipantEntity? otherPartyFor(int? currentUserId) {
    if (counterpart != null) return counterpart;
    if (currentUserId != null) {
      if (currentUserId == buyerId) return seller;
      if (currentUserId == sellerId) return buyer;
    }
    return seller ?? buyer;
  }

  ConversationEntity copyWith({
    int? unreadCount,
    MessageEntity? lastMessage,
    DateTime? lastMessageAt,
  }) {
    return ConversationEntity(
      id: id,
      listingId: listingId,
      buyerId: buyerId,
      sellerId: sellerId,
      listing: listing,
      buyer: buyer,
      seller: seller,
      counterpart: counterpart,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        listingId,
        buyerId,
        sellerId,
        listing,
        buyer,
        seller,
        counterpart,
        lastMessage,
        unreadCount,
        lastMessageAt,
        createdAt,
      ];
}
