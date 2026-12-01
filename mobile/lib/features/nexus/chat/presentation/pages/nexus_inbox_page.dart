import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../auth/presentation/cubit/auth_state.dart';
import '../../../listings/presentation/widgets/nexus_glass_card.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../cubit/conversations_cubit.dart';

class NexusInboxPage extends StatelessWidget {
  const NexusInboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ConversationsCubit>()..loadConversations(),
      child: const _NexusInboxView(),
    );
  }
}

class _NexusInboxView extends StatefulWidget {
  const _NexusInboxView();

  @override
  State<_NexusInboxView> createState() => _NexusInboxViewState();
}

class _NexusInboxViewState extends State<_NexusInboxView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final tab = _tabController.index == 0
            ? ConversationRoleFilter.buying
            : ConversationRoleFilter.selling;
        context.read<ConversationsCubit>().selectTab(tab);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int? _currentUserId(BuildContext context) {
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) return authState.user.id;
    } catch (_) {
      // AuthCubit may not be provided in isolated widget tests.
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        title: const Text(
          'Nexus Inbox',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight),
          child: BlocBuilder<ConversationsCubit, ConversationsState>(
            builder: (context, state) {
              final buyingUnread =
                  state is ConversationsLoaded ? state.buyingUnreadCount : 0;
              final sellingUnread =
                  state is ConversationsLoaded ? state.sellingUnreadCount : 0;

              return TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primaryCyan,
                labelColor: AppColors.primaryCyan,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: [
                  _TabWithBadge(label: 'Buying', unreadCount: buyingUnread),
                  _TabWithBadge(label: 'Selling', unreadCount: sellingUnread),
                ],
              );
            },
          ),
        ),
      ),
      body: BlocBuilder<ConversationsCubit, ConversationsState>(
        builder: (context, state) {
          if (state is ConversationsLoading || state is ConversationsInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is ConversationsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.stateError, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context
                          .read<ConversationsCubit>()
                          .loadConversations(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        foregroundColor: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ConversationsLoaded) {
            final currentUserId = _currentUserId(context);
            return TabBarView(
              controller: _tabController,
              children: [
                _ConversationList(
                  conversations: state.buyingConversations,
                  currentUserId: currentUserId,
                  emptyLabel: 'No buying conversations yet',
                  emptyHint:
                      'Open any listing on Nexus and tap Contact Seller to start chatting.',
                ),
                _ConversationList(
                  conversations: state.sellingConversations,
                  currentUserId: currentUserId,
                  emptyLabel: 'No selling conversations yet',
                  emptyHint:
                      'Messages from buyers interested in your listings will appear here.',
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TabWithBadge extends StatelessWidget {
  final String label;
  final int unreadCount;

  const _TabWithBadge({required this.label, required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (unreadCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.secondaryOrange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: AppColors.onSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  final List<ConversationEntity> conversations;
  final int? currentUserId;
  final String emptyLabel;
  final String emptyHint;

  const _ConversationList({
    required this.conversations,
    required this.currentUserId,
    required this.emptyLabel,
    required this.emptyHint,
  });

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primaryCyan,
        onRefresh: () => context
            .read<ConversationsCubit>()
            .loadConversations(showLoading: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.forum_outlined,
                          color: AppColors.textMuted, size: 52),
                      const SizedBox(height: 12),
                      Text(
                        emptyLabel,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        emptyHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryCyan,
      onRefresh: () => context
          .read<ConversationsCubit>()
          .loadConversations(showLoading: false),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: conversations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final conv = conversations[index];
          return _ConversationTile(
            conversation: conv,
            currentUserId: currentUserId,
            onTap: () async {
              context
                  .read<ConversationsCubit>()
                  .markConversationReadLocally(conv.id);
              await context.push('/nexus/chat/${conv.id}', extra: conv);
              if (context.mounted) {
                context
                    .read<ConversationsCubit>()
                    .loadConversations(showLoading: false);
              }
            },
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationEntity conversation;
  final int? currentUserId;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final other = conversation.otherPartyFor(currentUserId);
    final listing = conversation.listing;
    final lastMsg = conversation.lastMessage;
    final hasUnread = conversation.unreadCount > 0;

    final timeLabel = _formatTime(
      conversation.lastMessageAt ?? lastMsg?.createdAt ?? conversation.createdAt,
    );

    return NexusGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      borderColor: hasUnread
          ? AppColors.primaryCyan.withValues(alpha: 0.45)
          : AppColors.borderSubtle,
      child: Row(
        children: [
          _ListingThumbnail(imageUrl: listing?.primaryImage),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        other?.name ?? 'Nexus User',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeLabel,
                      style: TextStyle(
                        color: hasUnread
                            ? AppColors.primaryCyan
                            : AppColors.textMuted,
                        fontSize: 11,
                        fontWeight:
                            hasUnread ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                if (listing != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${listing.title} • ${listing.price.toStringAsFixed(0)} EGP',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lastMsg?.body ?? 'No messages yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasUnread
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight:
                              hasUnread ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (hasUnread) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCyan,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          conversation.unreadCount > 99
                              ? '99+'
                              : '${conversation.unreadCount}',
                          style: const TextStyle(
                            color: AppColors.onPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.difference(dt).inDays == 0) {
      return DateFormat.Hm().format(dt);
    }
    return DateFormat('MMM d').format(dt);
  }
}

class _ListingThumbnail extends StatelessWidget {
  final String? imageUrl;

  const _ListingThumbnail({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 54,
        height: 54,
        color: AppColors.surfaceElevated,
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.memory,
                  color: AppColors.textMuted,
                ),
              )
            : const Icon(Icons.memory, color: AppColors.textMuted),
      ),
    );
  }
}
