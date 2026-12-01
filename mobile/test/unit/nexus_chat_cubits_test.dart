import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/nexus/chat/domain/entities/conversation_entity.dart';
import 'package:cave_x/features/nexus/chat/domain/entities/message_entity.dart';
import 'package:cave_x/features/nexus/chat/domain/repositories/chat_repository.dart';
import 'package:cave_x/features/nexus/chat/presentation/cubit/chat_cubit.dart';
import 'package:cave_x/features/nexus/chat/presentation/cubit/conversations_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockChatRepository mockRepo;

  final now = DateTime(2026, 12, 1, 10, 0);

  final tBuyingConv = ConversationEntity(
    id: 1,
    listingId: 10,
    buyerId: 100,
    sellerId: 200,
    unreadCount: 2,
    createdAt: now,
  );

  final tSellingConv = ConversationEntity(
    id: 2,
    listingId: 11,
    buyerId: 300,
    sellerId: 100,
    unreadCount: 1,
    createdAt: now,
  );

  final tMsg1 = MessageEntity(
    id: 10,
    conversationId: 1,
    senderId: 200,
    body: 'Hello, still available!',
    createdAt: now,
  );

  final tMsg2 = MessageEntity(
    id: 11,
    conversationId: 1,
    senderId: 100,
    body: 'Call me on WhatsApp 01000000000',
    flags: const ['phone_number_early', 'whatsapp_keyword'],
    createdAt: now.add(const Duration(minutes: 1)),
  );

  setUpAll(() {
    registerFallbackValue(MessageType.text);
    registerFallbackValue(ConversationRoleFilter.buying);
  });

  setUp(() {
    mockRepo = MockChatRepository();
  });

  group('ConversationsCubit', () {
    blocTest<ConversationsCubit, ConversationsState>(
      'loads buying & selling conversations and computes unread counts',
      build: () {
        when(() => mockRepo.getConversations(
                role: ConversationRoleFilter.buying))
            .thenAnswer((_) async => [tBuyingConv]);
        when(() => mockRepo.getConversations(
                role: ConversationRoleFilter.selling))
            .thenAnswer((_) async => [tSellingConv]);
        return ConversationsCubit(repository: mockRepo);
      },
      act: (cubit) => cubit.loadConversations(),
      expect: () => [
        const ConversationsLoading(),
        ConversationsLoaded(
          buyingConversations: [tBuyingConv],
          sellingConversations: [tSellingConv],
          activeTab: ConversationRoleFilter.buying,
        ),
      ],
      verify: (cubit) {
        final loaded = cubit.state as ConversationsLoaded;
        expect(loaded.buyingUnreadCount, 2);
        expect(loaded.sellingUnreadCount, 1);
        expect(loaded.totalUnreadCount, 3);
      },
    );

    test('selectTab and markConversationReadLocally update state', () async {
      when(() => mockRepo.getConversations(role: ConversationRoleFilter.buying))
          .thenAnswer((_) async => [tBuyingConv]);
      when(() =>
              mockRepo.getConversations(role: ConversationRoleFilter.selling))
          .thenAnswer((_) async => [tSellingConv]);

      final cubit = ConversationsCubit(repository: mockRepo);
      await cubit.loadConversations();

      cubit.selectTab(ConversationRoleFilter.selling);
      expect(
        (cubit.state as ConversationsLoaded).activeTab,
        ConversationRoleFilter.selling,
      );

      cubit.markConversationReadLocally(1);
      expect((cubit.state as ConversationsLoaded).buyingUnreadCount, 0);
      await cubit.close();
    });
  });

  group('ChatCubit', () {
    test('initRoom loads conversation, messages, marks read, and detects scam flags',
        () async {
      when(() => mockRepo.getConversationDetail(1))
          .thenAnswer((_) async => tBuyingConv);
      when(() => mockRepo.getMessages(1, limit: 30)).thenAnswer(
        (_) async => MessagesPageEntity(messages: [tMsg1, tMsg2], hasMore: true),
      );
      when(() => mockRepo.markAsRead(1)).thenAnswer((_) async {});

      final cubit = ChatCubit(repository: mockRepo);
      await cubit.initRoom(1);

      expect(cubit.state, isA<ChatLoaded>());
      final loaded = cubit.state as ChatLoaded;
      expect(loaded.messages.length, 2);
      expect(loaded.hasMoreOlder, isTrue);
      expect(loaded.hasScamWarning, isTrue);
      expect(
        loaded.scamFlags,
        containsAll(['phone_number_early', 'whatsapp_keyword']),
      );
      verify(() => mockRepo.markAsRead(1)).called(1);
      await cubit.close();
    });

    test('optimistic send failure marks message failed and retry succeeds with same client_uuid',
        () async {
      when(() => mockRepo.getMessages(1, limit: 30)).thenAnswer(
        (_) async => MessagesPageEntity(messages: [tMsg1], hasMore: false),
      );
      when(() => mockRepo.markAsRead(1)).thenAnswer((_) async {});

      String? capturedUuid;
      when(
        () => mockRepo.sendMessage(
          1,
          body: any(named: 'body'),
          clientUuid: any(named: 'clientUuid'),
          type: any(named: 'type'),
          metadata: any(named: 'metadata'),
        ),
      ).thenAnswer((inv) async {
        capturedUuid = inv.namedArguments[#clientUuid] as String;
        throw const NetworkException('Offline');
      });

      final cubit = ChatCubit(repository: mockRepo);
      await cubit.initRoom(1, initialConversation: tBuyingConv);

      await cubit.sendMessage(1, body: 'Test offer', currentUserId: 100);

      var loaded = cubit.state as ChatLoaded;
      expect(loaded.messages.length, 2);
      expect(loaded.messages.last.isFailed, isTrue);
      expect(loaded.messages.last.clientUuid, isNotNull);
      final uuid = loaded.messages.last.clientUuid!;
      expect(capturedUuid, uuid);

      // Now mock success on retry
      when(
        () => mockRepo.sendMessage(
          1,
          body: 'Test offer',
          clientUuid: uuid,
          type: MessageType.text,
          metadata: null,
        ),
      ).thenAnswer(
        (_) async => MessageEntity(
          id: 99,
          conversationId: 1,
          senderId: 100,
          body: 'Test offer',
          clientUuid: uuid,
          createdAt: now.add(const Duration(minutes: 2)),
          deliveryStatus: MessageDeliveryStatus.sent,
        ),
      );

      await cubit.retryMessage(1, uuid);
      loaded = cubit.state as ChatLoaded;
      expect(loaded.messages.last.id, 99);
      expect(loaded.messages.last.isFailed, isFalse);
      await cubit.close();
    });

    test('loadOlderMessages uses beforeId and resync uses afterId', () async {
      when(() => mockRepo.getMessages(1, limit: 30)).thenAnswer(
        (_) async => MessagesPageEntity(messages: [tMsg1], hasMore: true),
      );
      when(() => mockRepo.markAsRead(1)).thenAnswer((_) async {});
      when(() => mockRepo.getMessages(1, beforeId: 10, limit: 30)).thenAnswer(
        (_) async => MessagesPageEntity(
          messages: [
            MessageEntity(
              id: 5,
              conversationId: 1,
              senderId: 100,
              body: 'Older msg',
              createdAt: now.subtract(const Duration(minutes: 5)),
            ),
          ],
          hasMore: false,
        ),
      );
      when(() => mockRepo.getMessages(1, afterId: 10, limit: 50)).thenAnswer(
        (_) async => MessagesPageEntity(messages: [tMsg2], hasMore: false),
      );

      final cubit = ChatCubit(repository: mockRepo);
      await cubit.initRoom(1, initialConversation: tBuyingConv);

      await cubit.loadOlderMessages(1);
      var loaded = cubit.state as ChatLoaded;
      expect(loaded.messages.first.id, 5);
      expect(loaded.hasMoreOlder, isFalse);

      await cubit.resync(1);
      loaded = cubit.state as ChatLoaded;
      expect(loaded.messages.map((m) => m.id).toList(), [5, 10, 11]);
      await cubit.close();
    });
  });
}
