import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../domain/entities/deal_entity.dart';

class DealStatusBanner extends StatelessWidget {
  final DealEntity deal;
  final bool isCancelling;
  final ValueChanged<String> onCancel;
  final VoidCallback? onProposeMeetup;
  final VoidCallback? onOpenMeetup;
  final VoidCallback? onWriteReview;

  const DealStatusBanner({
    super.key,
    required this.deal,
    this.isCancelling = false,
    required this.onCancel,
    this.onProposeMeetup,
    this.onOpenMeetup,
    this.onWriteReview,
  });

  Future<void> _showCancelDialog(BuildContext context) async {
    final reasonController = TextEditingController();
    String? errorText;

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderSubtle),
          ),
          title: const Text(
            'Cancel Deal',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cancelling will release the listing reservation back to active.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  'Changed mind',
                  'Buyer unresponsive',
                  'Found another item',
                ].map((preset) {
                  return ActionChip(
                    backgroundColor: AppColors.surfaceElevated,
                    side: const BorderSide(color: AppColors.borderSubtle),
                    label: Text(
                      preset,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        reasonController.text = preset;
                        errorText = null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 2,
                onChanged: (_) {
                  if (errorText != null) {
                    setState(() => errorText = null);
                  }
                },
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Reason for cancellation...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  errorText: errorText,
                  filled: true,
                  fillColor: AppColors.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Keep Deal',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final text = reasonController.text.trim();
                if (text.isEmpty) {
                  setState(() => errorText = 'Please enter a reason');
                  return;
                }
                Navigator.of(dialogContext).pop(text);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stateError,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Cancel'),
            ),
          ],
        ),
      ),
    );

    reasonController.dispose();
    if (reason != null && reason.isNotEmpty) {
      onCancel(reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (deal.status) {
      DealStatus.offerAccepted ||
      DealStatus.meetupProposed ||
      DealStatus.meetupConfirmed ||
      DealStatus.met =>
        AppColors.primaryCyan,
      DealStatus.completed => AppColors.stateSuccess,
      DealStatus.cancelled || DealStatus.expired => AppColors.stateError,
      DealStatus.disputed => AppColors.stateWarning,
      DealStatus.negotiating => AppColors.textSecondary,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(color: statusColor.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.handshake_outlined, size: 18, color: statusColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deal: ${deal.status.label} • ${deal.agreedPrice.toStringAsFixed(0)} EGP',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (deal.status == DealStatus.cancelled &&
                    deal.cancelReason != null &&
                    deal.cancelReason!.isNotEmpty)
                  Text(
                    'Reason: ${deal.cancelReason}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          if ((deal.status == DealStatus.offerAccepted ||
                  deal.status == DealStatus.meetupProposed) &&
              onProposeMeetup != null)
            TextButton(
              onPressed: onProposeMeetup,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryCyan,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Meetup',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          if ((deal.status == DealStatus.meetupConfirmed ||
                  deal.status == DealStatus.met) &&
              onOpenMeetup != null)
            TextButton(
              onPressed: onOpenMeetup,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryCyan,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Handshake',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          if (deal.status == DealStatus.completed && onWriteReview != null)
            TextButton(
              onPressed: onWriteReview,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.stateSuccess,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Review',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          if (deal.canCancel)
            isCancelling
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.stateError,
                    ),
                  )
                : TextButton(
                    onPressed: () => _showCancelDialog(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.stateError,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Cancel Deal',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}
