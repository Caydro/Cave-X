import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../chat/domain/entities/message_entity.dart';
import '../../domain/entities/offer_entity.dart';

class OfferMessageCard extends StatelessWidget {
  final MessageEntity message;
  final bool isMine;
  final bool isSubmitting;
  final void Function(int offerId)? onAccept;
  final void Function(int offerId)? onDecline;
  final void Function(int offerId, double currentAmount)? onCounter;

  const OfferMessageCard({
    super.key,
    required this.message,
    required this.isMine,
    this.isSubmitting = false,
    this.onAccept,
    this.onDecline,
    this.onCounter,
  });

  int? get _offerId {
    final meta = message.metadata;
    if (meta == null) return null;
    return (meta['offer_id'] as num?)?.toInt() ??
        (meta['id'] as num?)?.toInt();
  }

  double _extractAmount() {
    final meta = message.metadata;
    if (meta != null) {
      final raw = meta['amount'];
      if (raw is num) return raw.toDouble();
      if (raw is String) {
        final parsed = double.tryParse(raw);
        if (parsed != null) return parsed;
      }
    }
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(message.body);
    if (match != null) {
      return double.tryParse(match.group(1)!) ?? 0;
    }
    return 0;
  }

  OfferStatus get _status {
    final meta = message.metadata;
    final raw = meta?['status'] as String?;
    return OfferStatus.fromString(raw);
  }

  bool get _isCounter => message.metadata?['parent_offer_id'] != null;

  @override
  Widget build(BuildContext context) {
    final offerId = _offerId;
    final amount = _extractAmount();
    final status = _status;
    final note = message.metadata?['message'] as String?;
    final showActions = !isMine && status.isPending && offerId != null;

    final statusColor = switch (status) {
      OfferStatus.accepted => AppColors.stateSuccess,
      OfferStatus.declined || OfferStatus.rejected => AppColors.stateError,
      OfferStatus.countered => AppColors.stateWarning,
      OfferStatus.withdrawn || OfferStatus.expired => AppColors.textMuted,
      OfferStatus.pending => AppColors.primaryCyan,
    };

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.55),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 16,
                  color: statusColor,
                ),
                const SizedBox(width: 6),
                Text(
                  _isCounter ? 'Counter Offer' : 'Price Offer',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.label.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amount > 0 ? '${amount.toStringAsFixed(0)} EGP' : message.body,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (note != null && note.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ] else if (amount > 0 && message.body.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                message.body,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
            if (showActions) ...[
              const SizedBox(height: 12),
              if (isSubmitting)
                const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryCyan,
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            onAccept != null ? () => onAccept!(offerId) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.stateSuccess,
                          foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Accept',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onCounter != null
                            ? () => onCounter!(offerId, amount)
                            : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryCyan,
                          side: const BorderSide(color: AppColors.primaryCyan),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Counter',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDecline != null
                            ? () => onDecline!(offerId)
                            : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.stateError,
                          side: const BorderSide(color: AppColors.stateError),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Decline',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
            const SizedBox(height: 6),
            Text(
              DateFormat.Hm().format(message.createdAt),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
