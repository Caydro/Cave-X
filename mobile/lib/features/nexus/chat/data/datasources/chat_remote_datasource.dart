import '../../../../../core/network/api_client.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ConversationModel>> getConversations({
    ConversationRoleFilter? role,
  });

  Future<ConversationModel> getOrCreateConversation({required int listingId});

  Future<ConversationModel> getConversationDetail(int conversationId);

  Future<MessagesPageModel> getMessages(
    int conversationId, {
    int? beforeId,
    int? afterId,
    int limit = 30,
  });

  Future<MessageModel> sendMessage(
    int conversationId, {
    required String body,
    required String clientUuid,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  });

  Future<void> markAsRead(int conversationId);

  Future<void> sendTyping(int conversationId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final ApiClient apiClient;

  ChatRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ConversationModel>> getConversations({
    ConversationRoleFilter? role,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/conversations',
      queryParameters: {
        if (role != null) 'role': role.value,
      },
    );
    final body = response.data ?? <String, dynamic>{};
    final data = body['data'];
    final list = data is List ? data : <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ConversationModel.fromJson)
        .toList();
  }

  @override
  Future<ConversationModel> getOrCreateConversation({
    required int listingId,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/conversations',
      data: {'listing_id': listingId},
    );
    final body = response.data ?? <String, dynamic>{};
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return ConversationModel.fromJson(data);
  }

  @override
  Future<ConversationModel> getConversationDetail(int conversationId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/conversations/$conversationId',
    );
    final body = response.data ?? <String, dynamic>{};
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return ConversationModel.fromJson(data);
  }

  @override
  Future<MessagesPageModel> getMessages(
    int conversationId, {
    int? beforeId,
    int? afterId,
    int limit = 30,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/conversations/$conversationId/messages',
      queryParameters: {
        'limit': limit,
        if (beforeId != null) 'before_id': beforeId,
        if (afterId != null) 'after_id': afterId,
      },
    );
    final body = response.data ?? <String, dynamic>{};
    return MessagesPageModel.fromJson(body);
  }

  @override
  Future<MessageModel> sendMessage(
    int conversationId, {
    required String body,
    required String clientUuid,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/conversations/$conversationId/messages',
      data: {
        'body': body,
        'client_uuid': clientUuid,
        'type': type.value,
        if (metadata != null) 'metadata': metadata,
      },
    );
    final resBody = response.data ?? <String, dynamic>{};
    final data = resBody['data'] is Map<String, dynamic>
        ? resBody['data'] as Map<String, dynamic>
        : resBody;
    return MessageModel.fromJson(data);
  }

  @override
  Future<void> markAsRead(int conversationId) async {
    await apiClient.patch<Map<String, dynamic>>(
      'nexus/conversations/$conversationId/read',
    );
  }

  @override
  Future<void> sendTyping(int conversationId) async {
    await apiClient.post<Map<String, dynamic>>(
      'nexus/conversations/$conversationId/typing',
    );
  }
}
