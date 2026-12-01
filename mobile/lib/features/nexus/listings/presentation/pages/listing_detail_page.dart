import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../deals/domain/repositories/deals_repository.dart';
import '../../../deals/presentation/widgets/offer_sheet.dart';
import '../../../profile/presentation/widgets/report_sheet.dart';
import '../../domain/entities/listing_entity.dart';
import '../cubit/listing_detail_cubit.dart';
import '../widgets/nexus_glass_card.dart';

class ListingDetailPage extends StatelessWidget {
  final int listingId;

  const ListingDetailPage({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ListingDetailCubit>()..fetchDetail(listingId),
      child: _ListingDetailView(listingId: listingId),
    );
  }
}

class _ListingDetailView extends StatelessWidget {
  final int listingId;

  const _ListingDetailView({required this.listingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        title: const Text(
          'Listing Details',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          BlocBuilder<ListingDetailCubit, ListingDetailState>(
            builder: (context, state) {
              if (state is! ListingDetailLoaded) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Report Listing',
                icon: const Icon(
                  Icons.flag_outlined,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => ReportSheet.show(
                  context,
                  reportableType: 'listing',
                  reportableId: state.listing.id,
                  title: 'Report Listing',
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ListingDetailCubit, ListingDetailState>(
        builder: (context, state) {
          if (state is ListingDetailLoading || state is ListingDetailInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is ListingDetailError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.stateError),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<ListingDetailCubit>()
                          .fetchDetail(listingId),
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

          if (state is ListingDetailLoaded) {
            final listing = state.listing;
            return _DetailBody(listing: listing);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final ListingEntity listing;

  const _DetailBody({required this.listing});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Gallery
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 240,
                    width: double.infinity,
                    color: AppColors.surfaceElevated,
                    child: listing.images.isNotEmpty
                        ? PageView.builder(
                            itemCount: listing.images.length,
                            itemBuilder: (_, idx) => Image.network(
                              listing.images[idx],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image_outlined,
                                    size: 48, color: AppColors.textMuted),
                              ),
                            ),
                          )
                        : const Center(
                            child: Icon(Icons.memory_rounded,
                                size: 64, color: AppColors.textMuted),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category & Condition Badges
                Row(
                  children: [
                    _Badge(
                      label: listing.category.toUpperCase(),
                      color: AppColors.primaryCyan,
                    ),
                    const SizedBox(width: 8),
                    _Badge(
                      label: listing.condition.label,
                      color: AppColors.stateSuccess,
                    ),
                    if (listing.isNegotiable) ...[
                      const SizedBox(width: 8),
                      const _Badge(
                        label: 'NEGOTIABLE',
                        color: AppColors.stateWarning,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Title & Price
                Text(
                  listing.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'EGP ${listing.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.primaryCyan,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (listing.location != null &&
                    listing.location!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        listing.location!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),

                // Description
                NexusGlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DESCRIPTION',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        listing.description,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Seller Card
                if (listing.seller != null)
                  NexusGlassCard(
                    onTap: () =>
                        context.push('/nexus/seller/${listing.seller!.id}'),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            listing.seller!.name.isNotEmpty
                                ? listing.seller!.name[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                listing.seller!.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              if (listing.seller!.completedTrades != null)
                                Text(
                                  '${listing.seller!.completedTrades} completed trades',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (listing.seller!.rating != null)
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: AppColors.stateWarning, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                listing.seller!.rating!.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Bottom Action Bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.surfaceBase,
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: _ContactSellerButton(listingId: listing.id),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MakeOfferButton(listing: listing),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactSellerButton extends StatefulWidget {
  final int listingId;

  const _ContactSellerButton({required this.listingId});

  @override
  State<_ContactSellerButton> createState() => _ContactSellerButtonState();
}

class _ContactSellerButtonState extends State<_ContactSellerButton> {
  bool _isOpening = false;

  Future<void> _openChat() async {
    if (_isOpening) return;
    setState(() => _isOpening = true);
    try {
      final conv = await sl<ChatRepository>()
          .getOrCreateConversation(listingId: widget.listingId);
      if (!mounted) return;
      context.push('/nexus/chat/${conv.id}', extra: conv);
    } on NetworkException catch (e) {
      _showError(e.message);
    } on ServerException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isOpening = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.stateError,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isOpening ? null : _openChat,
      icon: _isOpening
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.onPrimary,
              ),
            )
          : const Icon(Icons.chat_bubble_outline),
      label: Text(
        _isOpening ? 'Opening Chat...' : 'Chat',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryCyan,
        foregroundColor: AppColors.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _MakeOfferButton extends StatefulWidget {
  final ListingEntity listing;

  const _MakeOfferButton({required this.listing});

  @override
  State<_MakeOfferButton> createState() => _MakeOfferButtonState();
}

class _MakeOfferButtonState extends State<_MakeOfferButton> {
  bool _isSubmitting = false;

  Future<void> _openOfferSheet() async {
    if (_isSubmitting) return;
    await OfferSheet.show(
      context,
      listingTitle: widget.listing.title,
      askingPrice: widget.listing.price,
      onSubmit: _submitOffer,
    );
  }

  Future<void> _submitOffer(double amount, String? message) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      final conv = await sl<ChatRepository>()
          .getOrCreateConversation(listingId: widget.listing.id);
      await sl<DealsRepository>().sendOffer(
        conversationId: conv.id,
        amount: amount,
        message: message,
      );
      if (!mounted) return;
      context.push('/nexus/chat/${conv.id}', extra: conv);
    } on NetworkException catch (e) {
      _showError(e.message);
    } on ServerException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.stateError,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.listing.status == ListingStatus.active;
    return OutlinedButton.icon(
      onPressed: (!isActive || _isSubmitting) ? null : _openOfferSheet,
      icon: _isSubmitting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryCyan,
              ),
            )
          : const Icon(Icons.local_offer_outlined),
      label: Text(
        isActive
            ? (_isSubmitting ? 'Sending...' : 'Make Offer')
            : widget.listing.status.label,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryCyan,
        side: BorderSide(
          color: isActive ? AppColors.primaryCyan : AppColors.borderSubtle,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
