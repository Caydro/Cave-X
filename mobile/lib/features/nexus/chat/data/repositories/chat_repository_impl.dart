import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ConversationEntity>> getConversations({
    ConversationRoleFilter? role,
  }) {
    return remoteDataSource.getConversations(role: role);
  }

  @override
  Future<ConversationEntity> getOrCreateConversation({required int listingId}) {
    return remoteDataSource.getOrCreateConversation(listingId: listingId);
  }

  @override
  Future<ConversationEntity> getConversationDetail(int conversationId) {
    return remoteDataSource.getConversationDetail(conversationId);
  }

  @override
  Future<MessagesPageEntity> getMessages(
    int conversationId, {
    int? beforeId,
    int? afterId,
    int limit = 30,
  }) {
    return remoteDataSource.getMessages(
      conversationId,
      beforeId: beforeId,
      afterId: afterId,
      limit: limit,
    );
  }

  @override
  Future<MessageEntity> sendMessage(
    int conversationId, {
    required String body,
    required String clientUuid,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  }) {
    return remoteDataSource.sendMessage(
      conversationId,
      body: body,
      clientUuid: clientUuid,
      type: type,
      metadata: metadata,
    );
  }

  @override
  Future<void> markAsRead(int conversationId) {
    return remoteDataSource.markAsRead(conversationId);
  }

  @override
  Future<void> sendTyping(int conversationId) {
    return remoteDataSource.sendTyping(conversationId);
  }
}
