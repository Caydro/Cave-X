import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../cubit/review_cubit.dart';

class WriteReviewSheet extends StatefulWidget {
  final int dealId;
  final int revieweeId;
  final VoidCallback? onSubmitted;

  const WriteReviewSheet({
    super.key,
    required this.dealId,
    required this.revieweeId,
    this.onSubmitted,
  });

  static Future<void> show(
    BuildContext context, {
    required int dealId,
    required int revieweeId,
    VoidCallback? onSubmitted,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider(
        create: (_) => sl<ReviewCubit>(),
        child: WriteReviewSheet(
          dealId: dealId,
          revieweeId: revieweeId,
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }

  @override
  State<WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<WriteReviewSheet> {
  final _commentController = TextEditingController();
  int _rating = 5;
  final Set<String> _selectedTags = {};

  static const _availableTags = [
    'On Time',
    'Accurate Listing',
    'Friendly',
    'Smooth Handshake',
    'Fair Price',
    'Well Packaged',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocConsumer<ReviewCubit, ReviewState>(
      listener: (context, state) {
        if (state is ReviewSubmitted) {
          Navigator.of(context).pop();
          widget.onSubmitted?.call();
        } else if (state is ReviewError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.stateError,
            ),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state is ReviewSubmitting;

        return Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Rate Your Experience',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your review helps keep Nexus P2P safe and transparent.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),

                // 1-5 Star Selector
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      final filled = star <= _rating;
                      return IconButton(
                        iconSize: 38,
                        onPressed: isSubmitting
                            ? null
                            : () => setState(() => _rating = star),
                        icon: Icon(
                          filled ? Icons.star_rounded : Icons.star_border_rounded,
                          color: filled
                              ? AppColors.stateWarning
                              : AppColors.textMuted,
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                // Tags
                const Text(
                  'Highlights (Optional)',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableTags.map((tag) {
                    final selected = _selectedTags.contains(tag);
                    return FilterChip(
                      selected: selected,
                      onSelected: isSubmitting
                          ? null
                          : (value) {
                              setState(() {
                                if (value) {
                                  _selectedTags.add(tag);
                                } else {
                                  _selectedTags.remove(tag);
                                }
                              });
                            },
                      selectedColor:
                          AppColors.primaryCyan.withValues(alpha: 0.2),
                      backgroundColor: AppColors.surfaceElevated,
                      checkmarkColor: AppColors.primaryCyan,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.borderSubtle,
                      ),
                      label: Text(
                        tag,
                        style: TextStyle(
                          color: selected
                              ? AppColors.primaryCyan
                              : AppColors.textPrimary,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Comment
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  maxLength: 500,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Share details about the meetup or item condition...',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSubmitting
                        ? null
                        : () => context.read<ReviewCubit>().submitReview(
                              widget.dealId,
                              rating: _rating,
                              comment: _commentController.text,
                              tags: _selectedTags.toList(),
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryCyan,
                      foregroundColor: AppColors.onPrimary,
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
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text(
                            'Submit Review',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
