import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';

enum ConversationRoleFilter {
  buying('buying'),
  selling('selling');

  final String value;
  const ConversationRoleFilter(this.value);
}

abstract class ChatRepository {
  Future<List<ConversationEntity>> getConversations({
    ConversationRoleFilter? role,
  });

  Future<ConversationEntity> getOrCreateConversation({
    required int listingId,
  });

  Future<ConversationEntity> getConversationDetail(int conversationId);

  Future<MessagesPageEntity> getMessages(
    int conversationId, {
    int? beforeId,
    int? afterId,
    int limit = 30,
  });

  Future<MessageEntity> sendMessage(
    int conversationId, {
    required String body,
    required String clientUuid,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  });

  Future<void> markAsRead(int conversationId);

  Future<void> sendTyping(int conversationId);
}
