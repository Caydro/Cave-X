import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../auth/presentation/cubit/auth_state.dart';
import '../../../deals/domain/entities/deal_entity.dart';
import '../../../deals/presentation/cubit/deal_cubit.dart';
import '../../../listings/presentation/widgets/nexus_glass_card.dart';
import '../../../reviews/presentation/widgets/write_review_sheet.dart';
import '../../domain/entities/meetup_entity.dart';
import '../cubit/meetup_cubit.dart';

class NexusMeetupDetailPage extends StatelessWidget {
  final int dealId;
  final MeetupEntity? initialMeetup;

  const NexusMeetupDetailPage({
    super.key,
    required this.dealId,
    this.initialMeetup,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<DealCubit>()..fetchDeal(dealId),
        ),
        BlocProvider(
          create: (_) => sl<MeetupCubit>(),
        ),
      ],
      child: _MeetupDetailView(
        dealId: dealId,
        initialMeetup: initialMeetup,
      ),
    );
  }
}

class _MeetupDetailView extends StatefulWidget {
  final int dealId;
  final MeetupEntity? initialMeetup;

  const _MeetupDetailView({
    required this.dealId,
    this.initialMeetup,
  });

  @override
  State<_MeetupDetailView> createState() => _MeetupDetailViewState();
}

class _MeetupDetailViewState extends State<_MeetupDetailView> {
  final _codeController = TextEditingController();
  HandshakeCodeEntity? _handshake;
  bool _hasArrived = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  int _resolveCurrentUserId(BuildContext context) {
    try {
      final auth = context.read<AuthCubit>().state;
      if (auth is Authenticated) return auth.user.id;
    } catch (_) {
      // AuthCubit may not be present in isolated tests.
    }
    return 0;
  }

  Future<void> _navigateToCoords(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await _copyCoordsFallback(lat, lng);
      }
    } catch (_) {
      await _copyCoordsFallback(lat, lng);
    }
  }

  Future<void> _copyCoordsFallback(double lat, double lng) async {
    final text = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not open maps. Coordinates copied: $text'),
        backgroundColor: AppColors.surfaceElevated,
      ),
    );
  }

  void _openReviewSheet(BuildContext context, DealEntity deal, int currentUserId) {
    final revieweeId =
        currentUserId == deal.buyerId ? deal.sellerId : deal.buyerId;
    WriteReviewSheet.show(
      context,
      dealId: deal.id,
      revieweeId: revieweeId,
      onSubmitted: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted! Thank you.'),
            backgroundColor: AppColors.stateSuccess,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        title: const Text(
          'Meetup & Handshake',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: BlocConsumer<MeetupCubit, MeetupState>(
        listener: (context, meetupState) {
          if (meetupState is MeetupArrived) {
            setState(() => _hasArrived = true);
            context.read<DealCubit>().setDeal(meetupState.deal);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Marked as arrived! Let's complete the handshake."),
                backgroundColor: AppColors.stateSuccess,
              ),
            );
          } else if (meetupState is HandshakeGenerated) {
            setState(() => _handshake = meetupState.handshake);
          } else if (meetupState is DealCompleted) {
            context.read<DealCubit>().setDeal(meetupState.deal);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Deal completed! Hardware handover verified.'),
                backgroundColor: AppColors.stateSuccess,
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
        builder: (context, meetupState) {
          return BlocBuilder<DealCubit, DealState>(
            builder: (context, dealState) {
              if (dealState is DealLoading || dealState is DealInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryCyan),
                );
              }
              if (dealState is DealError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.stateError,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          dealState.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context
                              .read<DealCubit>()
                              .fetchDeal(widget.dealId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryCyan,
                            foregroundColor: AppColors.onPrimary,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final DealEntity? deal = switch (dealState) {
                DealLoaded(:final deal) => deal,
                DealCancelling(:final deal) => deal,
                DealCancelled(:final deal) => deal,
                _ => null,
              };

              if (deal == null) return const SizedBox.shrink();

              final currentUserId = _resolveCurrentUserId(context);
              final isBuyer = currentUserId == deal.buyerId;
              final isSeller = currentUserId == deal.sellerId;
              final isSubmitting = meetupState is MeetupSubmitting;
              final meetup = widget.initialMeetup;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Deal Summary Card
                    NexusGlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryCyan.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.handshake_outlined,
                              color: AppColors.primaryCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Deal #${deal.id} • ${deal.status.label}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Agreed Price: ${deal.agreedPrice.toStringAsFixed(0)} EGP',
                                  style: const TextStyle(
                                    color: AppColors.primaryCyan,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Coordinates Preview & Navigation
                    if (meetup != null) ...[
                      NexusGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Meetup Coordinates',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              meetup.placeName,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (meetup.address.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                meetup.address,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.my_location,
                                    size: 16,
                                    color: AppColors.primaryCyan,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${meetup.lat.toStringAsFixed(6)}, ${meetup.lng.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontFamily: 'monospace',
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy coordinates',
                                    icon: const Icon(
                                      Icons.copy,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () =>
                                        _copyCoordsFallback(meetup.lat, meetup.lng),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 15,
                                  color: AppColors.primaryCyan,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat('EEE, MMM d, yyyy • hh:mm a')
                                      .format(meetup.scheduledAt.toLocal()),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _navigateToCoords(meetup.lat, meetup.lng),
                                icon: const Icon(
                                  Icons.navigation_outlined,
                                  color: AppColors.primaryCyan,
                                ),
                                label: const Text(
                                  'Navigate in Maps',
                                  style: TextStyle(
                                    color: AppColors.primaryCyan,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: AppColors.primaryCyan,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // "I'm Here" Arrival Button
                    if (!deal.isTerminal) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: (isSubmitting ||
                                  _hasArrived ||
                                  deal.status == DealStatus.met)
                              ? null
                              : () => context
                                  .read<MeetupCubit>()
                                  .markArrived(deal.id),
                          icon: Icon(
                            (_hasArrived || deal.status == DealStatus.met)
                                ? Icons.check_circle_outline
                                : Icons.where_to_vote_outlined,
                          ),
                          label: Text(
                            (_hasArrived || deal.status == DealStatus.met)
                                ? 'Arrived at Meetup'
                                : "I'm Here",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.stateSuccess,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Handshake Section
                    if (deal.status == DealStatus.completed) ...[
                      NexusGlassCard(
                        borderColor: AppColors.stateSuccess.withValues(alpha: 0.6),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.verified,
                              color: AppColors.stateSuccess,
                              size: 40,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Deal Completed!',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Leave a review to help build trust in the Nexus community.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: () => _openReviewSheet(
                                  context,
                                  deal,
                                  currentUserId,
                                ),
                                icon: const Icon(Icons.star_outline),
                                label: const Text(
                                  'Write a Review',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryCyan,
                                  foregroundColor: AppColors.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (!deal.isTerminal) ...[
                      if (isBuyer || !isSeller)
                        _BuyerHandshakeCard(
                          handshake: _handshake,
                          isSubmitting: isSubmitting,
                          onGenerate: () => context
                              .read<MeetupCubit>()
                              .generateHandshake(deal.id),
                        ),
                      if (isSeller) ...[
                        const SizedBox(height: 14),
                        _SellerHandshakeCard(
                          controller: _codeController,
                          isSubmitting: isSubmitting,
                          onComplete: () {
                            final code = _codeController.text.trim();
                            if (code.length != 4) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Enter the 4-digit handshake code from the buyer.',
                                  ),
                                  backgroundColor: AppColors.stateError,
                                ),
                              );
                              return;
                            }
                            context
                                .read<MeetupCubit>()
                                .completeDeal(deal.id, code: code);
                          },
                        ),
                      ],
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _BuyerHandshakeCard extends StatelessWidget {
  final HandshakeCodeEntity? handshake;
  final bool isSubmitting;
  final VoidCallback onGenerate;

  const _BuyerHandshakeCard({
    required this.handshake,
    required this.isSubmitting,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return NexusGlassCard(
      borderColor: AppColors.primaryCyan.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.qr_code_2, color: AppColors.primaryCyan, size: 20),
              SizedBox(width: 8),
              Text(
                'Buyer Handshake Code',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Inspect the hardware first. Only share this 4-digit code with the seller once you are ready to complete the deal.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          if (handshake != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryCyan),
              ),
              child: Column(
                children: [
                  Text(
                    handshake!.code,
                    style: const TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 12,
                    ),
                  ),
                  if (handshake!.expiresAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Expires at ${DateFormat('hh:mm a').format(handshake!.expiresAt!.toLocal())}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onGenerate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryCyan,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                handshake == null
                    ? 'Generate 4-Digit Code'
                    : 'Regenerate Code',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerHandshakeCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isSubmitting;
  final VoidCallback onComplete;

  const _SellerHandshakeCard({
    required this.controller,
    required this.isSubmitting,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return NexusGlassCard(
      borderColor: AppColors.secondaryOrange.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: AppColors.secondaryOrange,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Seller Handshake Verification',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter the 4-digit code shown on the buyer’s screen to finalize payment and mark the listing sold.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLength: 4,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 10,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Complete Deal',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
