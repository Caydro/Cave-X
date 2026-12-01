import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../chat/domain/entities/message_entity.dart';
import '../../domain/entities/meetup_entity.dart';

class MeetupMessageCard extends StatelessWidget {
  final MessageEntity message;
  final bool isMine;
  final bool isSubmitting;
  final void Function(int meetupId)? onAccept;
  final void Function(int meetupId)? onDecline;
  final VoidCallback? onSuggestAnother;
  final VoidCallback? onOpenDetails;

  const MeetupMessageCard({
    super.key,
    required this.message,
    required this.isMine,
    this.isSubmitting = false,
    this.onAccept,
    this.onDecline,
    this.onSuggestAnother,
    this.onOpenDetails,
  });

  int? get _meetupId {
    final meta = message.metadata;
    if (meta == null) return null;
    return (meta['meetup_id'] as num?)?.toInt() ??
        (meta['id'] as num?)?.toInt();
  }

  MeetupStatus get _status =>
      MeetupStatus.fromString(message.metadata?['status'] as String?);

  String get _placeName =>
      message.metadata?['place_name'] as String? ?? 'Meetup Spot';

  String get _address => message.metadata?['address'] as String? ?? '';

  DateTime? get _scheduledAt =>
      DateTime.tryParse(message.metadata?['scheduled_at']?.toString() ?? '');

  @override
  Widget build(BuildContext context) {
    final meetupId = _meetupId;
    final status = _status;
    final scheduledAt = _scheduledAt;
    final note = message.metadata?['note'] as String?;
    final showActions = !isMine && status.isProposed && meetupId != null;

    final statusColor = switch (status) {
      MeetupStatus.accepted => AppColors.stateSuccess,
      MeetupStatus.declined || MeetupStatus.cancelled => AppColors.stateError,
      MeetupStatus.replaced => AppColors.textMuted,
      MeetupStatus.proposed => AppColors.primaryCyan,
    };

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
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
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: statusColor),
                const SizedBox(width: 6),
                const Text(
                  'Meetup Proposal',
                  style: TextStyle(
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
            const SizedBox(height: 10),
            Text(
              _placeName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_address.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _address,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
            if (scheduledAt != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 14,
                    color: AppColors.primaryCyan,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('EEE, MMM d • hh:mm a').format(scheduledAt.toLocal()),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '"$note"',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (showActions) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          isSubmitting ? null : () => onAccept?.call(meetupId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.stateSuccess,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          isSubmitting ? null : () => onDecline?.call(meetupId),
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
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              if (onSuggestAnother != null) ...[
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: isSubmitting ? null : onSuggestAnother,
                    icon: const Icon(
                      Icons.edit_location_alt_outlined,
                      size: 15,
                      color: AppColors.primaryCyan,
                    ),
                    label: const Text(
                      'Suggest Another Spot',
                      style: TextStyle(
                        color: AppColors.primaryCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ] else if (status.isAccepted && onOpenDetails != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onOpenDetails,
                  icon: const Icon(
                    Icons.navigation_outlined,
                    size: 16,
                    color: AppColors.primaryCyan,
                  ),
                  label: const Text(
                    'Open Meetup & Handshake',
                    style: TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryCyan),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
