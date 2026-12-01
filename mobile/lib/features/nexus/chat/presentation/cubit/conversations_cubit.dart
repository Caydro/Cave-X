import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/chat_repository.dart';

abstract class ConversationsState extends Equatable {
  const ConversationsState();

  @override
  List<Object?> get props => [];
}

class ConversationsInitial extends ConversationsState {
  const ConversationsInitial();
}

class ConversationsLoading extends ConversationsState {
  const ConversationsLoading();
}

class ConversationsLoaded extends ConversationsState {
  final List<ConversationEntity> buyingConversations;
  final List<ConversationEntity> sellingConversations;
  final ConversationRoleFilter activeTab;

  const ConversationsLoaded({
    required this.buyingConversations,
    required this.sellingConversations,
    this.activeTab = ConversationRoleFilter.buying,
  });

  int get buyingUnreadCount =>
      buyingConversations.fold(0, (sum, c) => sum + c.unreadCount);

  int get sellingUnreadCount =>
      sellingConversations.fold(0, (sum, c) => sum + c.unreadCount);

  int get totalUnreadCount => buyingUnreadCount + sellingUnreadCount;

  List<ConversationEntity> get activeConversations =>
      activeTab == ConversationRoleFilter.buying
          ? buyingConversations
          : sellingConversations;

  ConversationsLoaded copyWith({
    List<ConversationEntity>? buyingConversations,
    List<ConversationEntity>? sellingConversations,
    ConversationRoleFilter? activeTab,
  }) {
    return ConversationsLoaded(
      buyingConversations: buyingConversations ?? this.buyingConversations,
      sellingConversations: sellingConversations ?? this.sellingConversations,
      activeTab: activeTab ?? this.activeTab,
    );
  }

  @override
  List<Object?> get props => [
        buyingConversations,
        sellingConversations,
        activeTab,
      ];
}

class ConversationsError extends ConversationsState {
  final String message;

  const ConversationsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ConversationsCubit extends Cubit<ConversationsState> {
  final ChatRepository repository;

  ConversationsCubit({required this.repository})
      : super(const ConversationsInitial());

  Future<void> loadConversations({bool showLoading = true}) async {
    final currentTab = state is ConversationsLoaded
        ? (state as ConversationsLoaded).activeTab
        : ConversationRoleFilter.buying;

    if (showLoading) {
      emit(const ConversationsLoading());
    }

    try {
      final results = await Future.wait([
        repository.getConversations(role: ConversationRoleFilter.buying),
        repository.getConversations(role: ConversationRoleFilter.selling),
      ]);

      emit(ConversationsLoaded(
        buyingConversations: results[0],
        sellingConversations: results[1],
        activeTab: currentTab,
      ));
    } on NetworkException catch (e) {
      emit(ConversationsError(e.message));
    } on ServerException catch (e) {
      emit(ConversationsError(e.message));
    } catch (e) {
      emit(ConversationsError(e.toString()));
    }
  }

  void selectTab(ConversationRoleFilter tab) {
    final current = state;
    if (current is ConversationsLoaded) {
      emit(current.copyWith(activeTab: tab));
    }
  }

  void markConversationReadLocally(int conversationId) {
    final current = state;
    if (current is! ConversationsLoaded) return;

    List<ConversationEntity> updateList(List<ConversationEntity> list) {
      return list
          .map((c) => c.id == conversationId ? c.copyWith(unreadCount: 0) : c)
          .toList();
    }

    emit(current.copyWith(
      buyingConversations: updateList(current.buyingConversations),
      sellingConversations: updateList(current.sellingConversations),
    ));
  }
}
