import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../auth/presentation/cubit/auth_state.dart';
import '../../../deals/domain/entities/deal_entity.dart';
import '../../../deals/presentation/cubit/deal_cubit.dart';
import '../../../deals/presentation/cubit/offer_cubit.dart';
import '../../../deals/presentation/widgets/deal_status_banner.dart';
import '../../../deals/presentation/widgets/offer_message_card.dart';
import '../../../deals/presentation/widgets/offer_sheet.dart';
import '../../../meetup/data/models/meetup_model.dart';
import '../../../meetup/domain/entities/meetup_entity.dart';
import '../../../meetup/presentation/cubit/meetup_cubit.dart';
import '../../../meetup/presentation/widgets/meetup_message_card.dart';
import '../../../reviews/presentation/widgets/write_review_sheet.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../cubit/chat_cubit.dart';

class NexusChatRoomPage extends StatelessWidget {
  final int conversationId;
  final ConversationEntity? initialConversation;
  final int? currentUserId;

  const NexusChatRoomPage({
    super.key,
    required this.conversationId,
    this.initialConversation,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ChatCubit>()
            ..initRoom(
              conversationId,
              initialConversation: initialConversation,
            ),
        ),
        BlocProvider(create: (_) => sl<OfferCubit>()),
        BlocProvider(create: (_) => sl<DealCubit>()),
        BlocProvider(create: (_) => sl<MeetupCubit>()),
      ],
      child: _NexusChatRoomView(
        conversationId: conversationId,
        currentUserId: currentUserId,
      ),
    );
  }
}

class _NexusChatRoomView extends StatefulWidget {
  final int conversationId;
  final int? currentUserId;

  const _NexusChatRoomView({
    required this.conversationId,
    this.currentUserId,
  });

  @override
  State<_NexusChatRoomView> createState() => _NexusChatRoomViewState();
}

class _NexusChatRoomViewState extends State<_NexusChatRoomView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  int? _requestedDealId;

  static const _quickReplies = [
    'Is this still available?',
    'What is your best price?',
    'Can we meet locally?',
    'Any warranty or box included?',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int _resolveCurrentUserId(BuildContext context, ConversationEntity? conv) {
    if (widget.currentUserId != null) return widget.currentUserId!;
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) return authState.user.id;
    } catch (_) {
      // AuthCubit may not be present in isolated tests.
    }
    return conv?.buyerId ?? 0;
  }

  void _sendText(BuildContext context, String text, int currentUserId) {
    if (text.trim().isEmpty) return;
    context.read<ChatCubit>().sendMessage(
          widget.conversationId,
          body: text,
          currentUserId: currentUserId,
        );
    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _maybeFetchDealFromMessages(
    BuildContext context,
    List<MessageEntity> messages,
  ) {
    final dealState = context.read<DealCubit>().state;
    if (dealState is! DealInitial) return;

    for (final msg in messages.reversed) {
      final rawDealId = msg.metadata?['deal_id'];
      final dealId = (rawDealId as num?)?.toInt();
      if (dealId != null && dealId > 0 && _requestedDealId != dealId) {
        _requestedDealId = dealId;
        context.read<DealCubit>().fetchDeal(dealId);
        break;
      }
    }
  }

  void _openOfferSheet(
    BuildContext context,
    ConversationEntity? conv, {
    int? counterOfferId,
    double? initialAmount,
  }) {
    final listing = conv?.listing;
    OfferSheet.show(
      context,
      listingTitle: listing?.title ?? 'Listing',
      askingPrice: listing?.price ?? 0,
      isCounter: counterOfferId != null,
      initialAmount: initialAmount,
      onSubmit: (amount, note) {
        final offerCubit = context.read<OfferCubit>();
        if (counterOfferId != null) {
          offerCubit.counterOffer(
            counterOfferId,
            amount: amount,
            message: note,
          );
        } else {
          offerCubit.sendOffer(
            conversationId: widget.conversationId,
            amount: amount,
            message: note,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OfferCubit, OfferState>(
          listener: (context, offerState) {
            if (offerState is OfferAccepted) {
              context.read<DealCubit>().setDeal(offerState.deal);
              context.read<ChatCubit>().resync(widget.conversationId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Offer accepted! Listing reserved.'),
                  backgroundColor: AppColors.stateSuccess,
                ),
              );
            } else if (offerState is OfferSuccess) {
              context.read<ChatCubit>().resync(widget.conversationId);
              if (offerState.notice != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(offerState.notice!),
                    backgroundColor: AppColors.surfaceElevated,
                  ),
                );
              }
            } else if (offerState is OfferConflict) {
              context.read<ChatCubit>().resync(widget.conversationId);
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: AppColors.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  title: const Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: AppColors.stateError, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Listing Unavailable',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  content: Text(
                    offerState.message,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            } else if (offerState is OfferError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(offerState.message),
                  backgroundColor: AppColors.stateError,
                ),
              );
            }
          },
        ),
        BlocListener<DealCubit, DealState>(
          listener: (context, dealState) {
            if (dealState is DealCancelled) {
              context.read<ChatCubit>().resync(widget.conversationId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Deal cancelled. Listing is active again.'),
                  backgroundColor: AppColors.stateWarning,
                ),
              );
            } else if (dealState is DealError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(dealState.message),
                  backgroundColor: AppColors.stateError,
                ),
              );
            }
          },
        ),
        BlocListener<MeetupCubit, MeetupState>(
          listener: (context, meetupState) {
            if (meetupState is MeetupUpdated) {
              context.read<ChatCubit>().resync(widget.conversationId);
              context.read<DealCubit>().fetchDeal(meetupState.meetup.dealId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    meetupState.meetup.status == MeetupStatus.accepted
                        ? 'Meetup accepted! See you there.'
                        : 'Meetup declined.',
                  ),
                  backgroundColor: meetupState.meetup.status == MeetupStatus.accepted
                      ? AppColors.stateSuccess
                      : AppColors.stateWarning,
                ),
              );
            } else if (meetupState is MeetupError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(meetupState.message),
                  backgroundColor: AppColors.stateError,
                ),
              );
            }
          },
        ),
      ],
      child: BlocConsumer<ChatCubit, ChatState>(
      listenWhen: (prev, curr) =>
          (curr is ChatLoaded &&
              curr.transientError != null &&
              (prev is! ChatLoaded ||
                  prev.transientError != curr.transientError)) ||
          (curr is ChatLoaded && prev is! ChatLoaded),
      listener: (context, state) {
        if (state is ChatLoaded) {
          _maybeFetchDealFromMessages(context, state.messages);
          if (state.transientError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.transientError!),
                backgroundColor: AppColors.stateError,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final conv = state is ChatLoaded ? state.conversation : null;
        final currentUserId = _resolveCurrentUserId(context, conv);
        final otherParty = conv?.otherPartyFor(currentUserId);

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceBase,
            title: InkWell(
              onTap: otherParty != null
                  ? () => context.push('/nexus/seller/${otherParty.id}')
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherParty?.name ?? 'Nexus Chat',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (conv?.listing != null)
                    Text(
                      conv!.listing!.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Sync messages',
                icon: const Icon(Icons.sync, color: AppColors.primaryCyan),
                onPressed: () =>
                    context.read<ChatCubit>().resync(widget.conversationId),
              ),
            ],
          ),
          body: switch (state) {
            ChatInitial() || ChatLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryCyan),
              ),
            ChatError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.stateError, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => context
                            .read<ChatCubit>()
                            .initRoom(widget.conversationId),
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
              ),
            ChatLoaded() => Column(
                children: [
                  if (state.conversation?.listing != null)
                    _PinnedListingHeader(
                      listing: state.conversation!.listing!,
                    ),
                  BlocBuilder<DealCubit, DealState>(
                    builder: (context, dealState) {
                      final DealEntity? deal = switch (dealState) {
                        DealLoaded(:final deal) => deal,
                        DealCancelling(:final deal) => deal,
                        DealCancelled(:final deal) => deal,
                        _ => null,
                      };
                      if (deal == null) return const SizedBox.shrink();
                      return DealStatusBanner(
                        deal: deal,
                        isCancelling: dealState is DealCancelling,
                        onCancel: (reason) => context
                            .read<DealCubit>()
                            .cancelDeal(deal.id, reason: reason),
                        onProposeMeetup: () async {
                          final result = await context.push(
                            '/nexus/location-picker',
                            extra: deal.id,
                          );
                          if (result != null && context.mounted) {
                            context.read<ChatCubit>().resync(widget.conversationId);
                            context.read<DealCubit>().fetchDeal(deal.id);
                          }
                        },
                        onOpenMeetup: () =>
                            context.push('/nexus/meetup/${deal.id}'),
                        onWriteReview: () {
                          final revieweeId = currentUserId == deal.buyerId
                              ? deal.sellerId
                              : deal.buyerId;
                          WriteReviewSheet.show(
                            context,
                            dealId: deal.id,
                            revieweeId: revieweeId,
                          );
                        },
                      );
                    },
                  ),
                  if (state.hasScamWarning)
                    _ScamWarningBanner(flags: state.scamFlags),
                  Expanded(
                    child: state.messages.isEmpty
                        ? _EmptyChatPlaceholder(
                            onQuickReply: (text) =>
                                _sendText(context, text, currentUserId),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            itemCount: state.messages.length +
                                (state.hasMoreOlder ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (state.hasMoreOlder && index == 0) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Center(
                                    child: state.isLoadingOlder
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.primaryCyan,
                                            ),
                                          )
                                        : TextButton.icon(
                                            onPressed: () => context
                                                .read<ChatCubit>()
                                                .loadOlderMessages(
                                                    widget.conversationId),
                                            icon: const Icon(
                                              Icons.history,
                                              size: 16,
                                              color: AppColors.primaryCyan,
                                            ),
                                            label: const Text(
                                              'Load older messages',
                                              style: TextStyle(
                                                  color: AppColors.primaryCyan),
                                            ),
                                          ),
                                  ),
                                );
                              }

                              final msgIndex =
                                  state.hasMoreOlder ? index - 1 : index;
                              final msg = state.messages[msgIndex];
                              final isMine = msg.senderId == currentUserId;

                              if (msg.type == MessageType.locationProposal) {
                                final meetupState =
                                    context.watch<MeetupCubit>().state;
                                final meetupId =
                                    (msg.metadata?['meetup_id'] as num?)
                                            ?.toInt() ??
                                        (msg.metadata?['id'] as num?)?.toInt();
                                final isSubmitting =
                                    meetupState is MeetupSubmitting &&
                                        (meetupState.activeMeetupId == null ||
                                            meetupState.activeMeetupId ==
                                                meetupId);
                                final rawDealId =
                                    (msg.metadata?['deal_id'] as num?)
                                            ?.toInt() ??
                                        _requestedDealId ??
                                        0;
                                return MeetupMessageCard(
                                  message: msg,
                                  isMine: isMine,
                                  isSubmitting: isSubmitting,
                                  onAccept: (id) => context
                                      .read<MeetupCubit>()
                                      .acceptMeetup(id),
                                  onDecline: (id) => context
                                      .read<MeetupCubit>()
                                      .declineMeetup(id),
                                  onSuggestAnother: rawDealId > 0
                                      ? () async {
                                          final res = await context.push(
                                            '/nexus/location-picker',
                                            extra: rawDealId,
                                          );
                                          if (res != null && context.mounted) {
                                            context.read<ChatCubit>().resync(
                                                  widget.conversationId,
                                                );
                                            context
                                                .read<DealCubit>()
                                                .fetchDeal(rawDealId);
                                          }
                                        }
                                      : null,
                                  onOpenDetails: rawDealId > 0
                                      ? () {
                                          final meetup = msg.metadata != null
                                              ? MeetupModel.fromJson(
                                                  msg.metadata!,
                                                )
                                              : null;
                                          context.push(
                                            '/nexus/meetup/$rawDealId',
                                            extra: meetup,
                                          );
                                        }
                                      : null,
                                );
                              }

                              if (msg.type == MessageType.offer) {
                                final offerState =
                                    context.watch<OfferCubit>().state;
                                final offerId =
                                    (msg.metadata?['offer_id'] as num?)
                                            ?.toInt() ??
                                        (msg.metadata?['id'] as num?)?.toInt();
                                final isSubmitting =
                                    offerState is OfferSubmitting &&
                                        (offerState.activeOfferId == null ||
                                            offerState.activeOfferId == offerId);
                                return OfferMessageCard(
                                  message: msg,
                                  isMine: isMine,
                                  isSubmitting: isSubmitting,
                                  onAccept: (id) => context
                                      .read<OfferCubit>()
                                      .acceptOffer(id),
                                  onDecline: (id) => context
                                      .read<OfferCubit>()
                                      .declineOffer(id),
                                  onCounter: (id, currentAmount) =>
                                      _openOfferSheet(
                                    context,
                                    conv,
                                    counterOfferId: id,
                                    initialAmount: currentAmount,
                                  ),
                                );
                              }

                              return _MessageBubble(
                                message: msg,
                                isMine: isMine,
                                onRetry: msg.clientUuid != null
                                    ? () => context
                                        .read<ChatCubit>()
                                        .retryMessage(widget.conversationId,
                                            msg.clientUuid!)
                                    : null,
                              );
                            },
                          ),
                  ),
                  _QuickRepliesBar(
                    replies: _quickReplies,
                    onTap: (reply) => _sendText(context, reply, currentUserId),
                  ),
                  _MessageComposer(
                    controller: _messageController,
                    onChanged: (_) => context
                        .read<ChatCubit>()
                        .notifyTyping(widget.conversationId),
                    onSend: () => _sendText(
                        context, _messageController.text, currentUserId),
                    onOpenOffer: () => _openOfferSheet(context, conv),
                  ),
                ],
              ),
            _ => const SizedBox.shrink(),
          },
        );
      },
      ),
    );
  }
}

class _PinnedListingHeader extends StatelessWidget {
  final ChatListingSummaryEntity listing;

  const _PinnedListingHeader({required this.listing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/nexus/listings/${listing.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          border: Border(
            bottom: BorderSide(color: AppColors.borderSubtle),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 42,
                height: 42,
                color: AppColors.surfaceElevated,
                child: listing.primaryImage != null &&
                        listing.primaryImage!.isNotEmpty
                    ? Image.network(
                        listing.primaryImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.memory,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      )
                    : const Icon(Icons.memory,
                        color: AppColors.textMuted, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${listing.price.toStringAsFixed(0)} EGP • ${listing.status.toUpperCase()}',
                    style: const TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ScamWarningBanner extends StatelessWidget {
  final List<String> flags;

  const _ScamWarningBanner({required this.flags});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.stateWarning.withValues(alpha: 0.12),
        border: Border(
          bottom: BorderSide(
            color: AppColors.stateWarning.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined,
              color: AppColors.stateWarning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Safety Guard: Stay on Nexus Chat for your protection. Avoid sharing phone numbers or paying via off-platform links (${flags.join(', ')}).',
              style: const TextStyle(
                color: AppColors.stateWarning,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMine;
  final VoidCallback? onRetry;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (message.type == MessageType.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              message.body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ),
      );
    }

    final bubbleColor = isMine
        ? AppColors.primaryContainer
        : AppColors.surfaceCard;
    final borderColor = message.hasScamWarning
        ? AppColors.stateWarning.withValues(alpha: 0.7)
        : isMine
            ? AppColors.primaryCyan.withValues(alpha: 0.45)
            : AppColors.borderSubtle;

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(14),
            topEnd: const Radius.circular(14),
            bottomStart: Radius.circular(isMine ? 14 : 4),
            bottomEnd: Radius.circular(isMine ? 4 : 14),
          ),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.body,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat.Hm().format(message.createdAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
                if (message.hasScamWarning) ...[
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 13,
                    color: AppColors.stateWarning,
                  ),
                ],
                if (isMine) ...[
                  const SizedBox(width: 6),
                  _DeliveryStatusIcon(status: message.deliveryStatus),
                ],
              ],
            ),
            if (isMine && message.isFailed && onRetry != null) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: onRetry,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh,
                        size: 14, color: AppColors.stateError),
                    SizedBox(width: 4),
                    Text(
                      'Failed • Tap to retry',
                      style: TextStyle(
                        color: AppColors.stateError,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeliveryStatusIcon extends StatelessWidget {
  final MessageDeliveryStatus status;

  const _DeliveryStatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MessageDeliveryStatus.sending => const Icon(
          Icons.schedule,
          size: 13,
          color: AppColors.textMuted,
        ),
      MessageDeliveryStatus.sent => const Icon(
          Icons.done,
          size: 14,
          color: AppColors.textSecondary,
        ),
      MessageDeliveryStatus.read => const Icon(
          Icons.done_all,
          size: 14,
          color: AppColors.primaryCyan,
        ),
      MessageDeliveryStatus.failed => const Icon(
          Icons.error_outline,
          size: 14,
          color: AppColors.stateError,
        ),
    };
  }
}

class _QuickRepliesBar extends StatelessWidget {
  final List<String> replies;
  final ValueChanged<String> onTap;

  const _QuickRepliesBar({
    required this.replies,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.surfaceBase,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: replies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final reply = replies[index];
          return ActionChip(
            backgroundColor: AppColors.surfaceCard,
            side: const BorderSide(color: AppColors.borderSubtle),
            label: Text(
              reply,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            onPressed: () => onTap(reply),
          );
        },
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;
  final VoidCallback onOpenOffer;

  const _MessageComposer({
    required this.controller,
    required this.onChanged,
    required this.onSend,
    required this.onOpenOffer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      color: AppColors.surfaceBase,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              tooltip: 'Make Offer',
              onPressed: onOpenOffer,
              icon: const Icon(
                Icons.local_offer_outlined,
                color: AppColors.primaryCyan,
              ),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceCard,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide:
                        const BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide:
                        const BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide:
                        const BorderSide(color: AppColors.primaryCyan),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onSend,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryCyan,
                foregroundColor: AppColors.onPrimary,
              ),
              icon: const Icon(Icons.send_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChatPlaceholder extends StatelessWidget {
  final ValueChanged<String> onQuickReply;

  const _EmptyChatPlaceholder({required this.onQuickReply});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chat_bubble_outline,
                color: AppColors.textMuted, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Start the conversation',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Send a message or tap a quick reply below.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () => onQuickReply('Is this still available?'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryCyan,
                side: const BorderSide(color: AppColors.primaryCyan),
              ),
              child: const Text('Ask if still available'),
            ),
          ],
        ),
      ),
    );
  }
}
