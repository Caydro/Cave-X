import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ChatLoaded extends ChatState {
  final ConversationEntity? conversation;
  final List<MessageEntity> messages;
  final bool hasMoreOlder;
  final bool isLoadingOlder;
  final bool isResyncing;
  final String? transientError;

  const ChatLoaded({
    this.conversation,
    required this.messages,
    this.hasMoreOlder = false,
    this.isLoadingOlder = false,
    this.isResyncing = false,
    this.transientError,
  });

  bool get hasScamWarning => messages.any((m) => m.hasScamWarning);

  List<String> get scamFlags {
    final set = <String>{};
    for (final m in messages) {
      set.addAll(m.flags);
    }
    return set.toList();
  }

  ChatLoaded copyWith({
    ConversationEntity? conversation,
    List<MessageEntity>? messages,
    bool? hasMoreOlder,
    bool? isLoadingOlder,
    bool? isResyncing,
    String? transientError,
    bool clearTransientError = false,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      isResyncing: isResyncing ?? this.isResyncing,
      transientError:
          clearTransientError ? null : (transientError ?? this.transientError),
    );
  }

  @override
  List<Object?> get props => [
        conversation,
        messages,
        hasMoreOlder,
        isLoadingOlder,
        isResyncing,
        transientError,
      ];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository repository;
  final Random _random = Random();
  DateTime? _lastTypingSentAt;

  ChatCubit({required this.repository}) : super(const ChatInitial());

  Future<void> initRoom(
    int conversationId, {
    ConversationEntity? initialConversation,
  }) async {
    emit(const ChatLoading());
    try {
      final conversationFuture = initialConversation != null
          ? Future.value(initialConversation)
          : repository.getConversationDetail(conversationId);

      final messagesFuture = repository.getMessages(conversationId, limit: 30);

      final conversation = await conversationFuture;
      final page = await messagesFuture;

      final sorted = _sortChronological(page.messages);
      emit(ChatLoaded(
        conversation: conversation,
        messages: sorted,
        hasMoreOlder: page.hasMore,
      ));

      // Best-effort mark as read on room entry.
      await markAsRead(conversationId);
    } on NetworkException catch (e) {
      emit(ChatError(e.message));
    } on ServerException catch (e) {
      emit(ChatError(e.message));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> loadOlderMessages(int conversationId) async {
    final current = state;
    if (current is! ChatLoaded ||
        current.isLoadingOlder ||
        !current.hasMoreOlder) {
      return;
    }

    final oldestServerMsg =
        current.messages.where((m) => m.id > 0).fold<int?>(
              null,
              (minId, m) => minId == null || m.id < minId ? m.id : minId,
            );
    if (oldestServerMsg == null) return;

    emit(current.copyWith(isLoadingOlder: true, clearTransientError: true));
    try {
      final page = await repository.getMessages(
        conversationId,
        beforeId: oldestServerMsg,
        limit: 30,
      );
      final latestState = state;
      if (latestState is! ChatLoaded) return;

      final merged = _mergeMessages(page.messages, latestState.messages);
      emit(latestState.copyWith(
        messages: merged,
        hasMoreOlder: page.hasMore,
        isLoadingOlder: false,
      ));
    } on NetworkException catch (e) {
      _emitTransientError(e.message);
    } on ServerException catch (e) {
      _emitTransientError(e.message);
    } catch (e) {
      _emitTransientError(e.toString());
    }
  }

  Future<void> resync(int conversationId) async {
    final current = state;
    if (current is! ChatLoaded || current.isResyncing) return;

    final latestServerId =
        current.messages.where((m) => m.id > 0).fold<int?>(
              null,
              (maxId, m) => maxId == null || m.id > maxId ? m.id : maxId,
            );

    emit(current.copyWith(isResyncing: true, clearTransientError: true));
    try {
      final page = await repository.getMessages(
        conversationId,
        afterId: latestServerId,
        limit: 50,
      );
      final latestState = state;
      if (latestState is! ChatLoaded) return;

      final merged = _mergeMessages(latestState.messages, page.messages);
      emit(latestState.copyWith(
        messages: merged,
        isResyncing: false,
      ));

      if (page.messages.isNotEmpty) {
        await markAsRead(conversationId);
      }
    } catch (_) {
      final latestState = state;
      if (latestState is ChatLoaded) {
        emit(latestState.copyWith(isResyncing: false));
      }
    }
  }

  Future<void> sendMessage(
    int conversationId, {
    required String body,
    required int currentUserId,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;

    final current = state;
    if (current is! ChatLoaded) return;

    final clientUuid = _generateClientUuid();
    final optimistic = MessageEntity(
      id: -DateTime.now().microsecondsSinceEpoch,
      conversationId: conversationId,
      senderId: currentUserId,
      type: type,
      body: trimmed,
      clientUuid: clientUuid,
      metadata: metadata,
      createdAt: DateTime.now(),
      deliveryStatus: MessageDeliveryStatus.sending,
    );

    emit(current.copyWith(
      messages: [...current.messages, optimistic],
      clearTransientError: true,
    ));

    await _dispatchSend(
      conversationId: conversationId,
      clientUuid: clientUuid,
      body: trimmed,
      type: type,
      metadata: metadata,
    );
  }

  Future<void> retryMessage(int conversationId, String clientUuid) async {
    final current = state;
    if (current is! ChatLoaded) return;

    final idx =
        current.messages.indexWhere((m) => m.clientUuid == clientUuid);
    if (idx == -1) return;

    final target = current.messages[idx];
    final updated = List<MessageEntity>.from(current.messages);
    updated[idx] = target.copyWith(
      deliveryStatus: MessageDeliveryStatus.sending,
    );

    emit(current.copyWith(
      messages: updated,
      clearTransientError: true,
    ));

    await _dispatchSend(
      conversationId: conversationId,
      clientUuid: clientUuid,
      body: target.body,
      type: target.type,
      metadata: target.metadata,
    );
  }

  Future<void> _dispatchSend({
    required int conversationId,
    required String clientUuid,
    required String body,
    required MessageType type,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final sent = await repository.sendMessage(
        conversationId,
        body: body,
        clientUuid: clientUuid,
        type: type,
        metadata: metadata,
      );

      final latest = state;
      if (latest is! ChatLoaded) return;

      final updated = latest.messages.map((m) {
        if (m.clientUuid == clientUuid) {
          return sent;
        }
        return m;
      }).toList();

      emit(latest.copyWith(messages: _sortChronological(updated)));
    } on NetworkException catch (e) {
      _markMessageFailed(clientUuid, e.message);
    } on ServerException catch (e) {
      _markMessageFailed(clientUuid, e.message);
    } catch (e) {
      _markMessageFailed(clientUuid, e.toString());
    }
  }

  void _markMessageFailed(String clientUuid, String errorMessage) {
    final latest = state;
    if (latest is! ChatLoaded) return;

    final updated = latest.messages.map((m) {
      if (m.clientUuid == clientUuid) {
        return m.copyWith(deliveryStatus: MessageDeliveryStatus.failed);
      }
      return m;
    }).toList();

    emit(latest.copyWith(
      messages: updated,
      transientError: errorMessage,
    ));
  }

  Future<void> markAsRead(int conversationId) async {
    try {
      await repository.markAsRead(conversationId);
    } catch (_) {
      // Non-fatal: read receipts sync on next poll/resync.
    }
  }

  Future<void> notifyTyping(int conversationId) async {
    final now = DateTime.now();
    if (_lastTypingSentAt != null &&
        now.difference(_lastTypingSentAt!).inSeconds < 3) {
      return;
    }
    _lastTypingSentAt = now;
    try {
      await repository.sendTyping(conversationId);
    } catch (_) {
      // Ignore typing broadcast failures.
    }
  }

  void _emitTransientError(String message) {
    final latest = state;
    if (latest is ChatLoaded) {
      emit(latest.copyWith(
        isLoadingOlder: false,
        transientError: message,
      ));
    }
  }

  List<MessageEntity> _sortChronological(List<MessageEntity> list) {
    final copy = List<MessageEntity>.from(list);
    copy.sort((a, b) {
      final timeCmp = a.createdAt.compareTo(b.createdAt);
      if (timeCmp != 0) return timeCmp;
      return a.id.compareTo(b.id);
    });
    return copy;
  }

  List<MessageEntity> _mergeMessages(
    List<MessageEntity> existing,
    List<MessageEntity> incoming,
  ) {
    final byKey = <String, MessageEntity>{};
    for (final m in existing) {
      final key = m.id > 0 ? 'id:${m.id}' : 'uuid:${m.clientUuid ?? m.id}';
      byKey[key] = m;
    }
    for (final m in incoming) {
      final key = m.id > 0 ? 'id:${m.id}' : 'uuid:${m.clientUuid ?? m.id}';
      // Also remove any optimistic placeholder with same clientUuid.
      if (m.clientUuid != null) {
        byKey.remove('uuid:${m.clientUuid}');
      }
      byKey[key] = m;
    }
    return _sortChronological(byKey.values.toList());
  }

  String _generateClientUuid() {
    String hex(int length) {
      final buffer = StringBuffer();
      for (var i = 0; i < length; i++) {
        buffer.write(_random.nextInt(16).toRadixString(16));
      }
      return buffer.toString();
    }

    return '${hex(8)}-${hex(4)}-4${hex(3)}-${(8 + _random.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
  }
}
