import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../listings/presentation/widgets/nexus_glass_card.dart';
import '../../../reviews/domain/entities/review_entity.dart';
import '../../domain/entities/seller_profile_entity.dart';
import '../cubit/seller_profile_cubit.dart';
import '../widgets/report_sheet.dart';

class SellerProfilePage extends StatelessWidget {
  final int userId;

  const SellerProfilePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SellerProfileCubit>()..fetchProfile(userId),
      child: _SellerProfileView(userId: userId),
    );
  }
}

class _SellerProfileView extends StatelessWidget {
  final int userId;

  const _SellerProfileView({required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SellerProfileCubit, SellerProfileState>(
      listener: (context, state) {
        if (state is SellerProfileLoaded && state.notice != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.notice!),
              backgroundColor: AppColors.surfaceElevated,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceBase,
            title: const Text(
              'Seller Profile',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            actions: [
              if (state is SellerProfileLoaded)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
                  color: AppColors.surfaceCard,
                  onSelected: (value) {
                    if (value == 'block') {
                      context.read<SellerProfileCubit>().toggleBlock();
                    } else if (value == 'report') {
                      ReportSheet.show(
                        context,
                        reportableType: 'user',
                        reportableId: state.profile.id,
                        title: 'Report ${state.profile.name}',
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Row(
                        children: [
                          Icon(
                            state.profile.isBlocked
                                ? Icons.lock_open_outlined
                                : Icons.block,
                            size: 18,
                            color: AppColors.stateWarning,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            state.profile.isBlocked
                                ? 'Unblock User'
                                : 'Block User',
                            style: const TextStyle(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'report',
                      child: Row(
                        children: [
                          Icon(
                            Icons.flag_outlined,
                            size: 18,
                            color: AppColors.stateError,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Report User',
                            style: TextStyle(color: AppColors.stateError),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: switch (state) {
            SellerProfileInitial() || SellerProfileLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryCyan),
              ),
            SellerProfileError(:final message) => Center(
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
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context
                            .read<SellerProfileCubit>()
                            .fetchProfile(userId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryCyan,
                          foregroundColor: AppColors.onPrimary,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            SellerProfileLoaded(:final profile, :final isActionLoading) =>
              _ProfileBody(
                profile: profile,
                isActionLoading: isActionLoading,
              ),
            _ => const SizedBox.shrink(),
          },
        );
      },
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final SellerProfileEntity profile;
  final bool isActionLoading;

  const _ProfileBody({
    required this.profile,
    required this.isActionLoading,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: NexusGlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.surfaceElevated,
                        child: Text(
                          profile.name.isNotEmpty
                              ? profile.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: AppColors.primaryCyan,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (profile.memberSince != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Member since ${DateFormat('MMM yyyy').format(profile.memberSince!)}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (profile.isBlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.stateError.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'BLOCKED',
                            style: TextStyle(
                              color: AppColors.stateError,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatTile(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.stateWarning,
                        value: profile.rating.toStringAsFixed(1),
                        label: '${profile.reviewsCount} Reviews',
                      ),
                      _StatTile(
                        icon: Icons.handshake_outlined,
                        iconColor: AppColors.stateSuccess,
                        value: '${profile.completedDealsCount}',
                        label: 'Completed Deals',
                      ),
                      _StatTile(
                        icon: Icons.inventory_2_outlined,
                        iconColor: AppColors.primaryCyan,
                        value: '${profile.activeListings.length}',
                        label: 'Active Listings',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isActionLoading
                              ? null
                              : () => context
                                  .read<SellerProfileCubit>()
                                  .toggleBlock(),
                          icon: Icon(
                            profile.isBlocked
                                ? Icons.lock_open_outlined
                                : Icons.block,
                            size: 16,
                            color: AppColors.stateWarning,
                          ),
                          label: Text(
                            profile.isBlocked ? 'Unblock' : 'Block',
                            style: const TextStyle(
                              color: AppColors.stateWarning,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.stateWarning),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ReportSheet.show(
                            context,
                            reportableType: 'user',
                            reportableId: profile.id,
                            title: 'Report ${profile.name}',
                          ),
                          icon: const Icon(
                            Icons.flag_outlined,
                            size: 16,
                            color: AppColors.stateError,
                          ),
                          label: const Text(
                            'Report',
                            style: TextStyle(
                              color: AppColors.stateError,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.stateError),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const TabBar(
            indicatorColor: AppColors.primaryCyan,
            labelColor: AppColors.primaryCyan,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Active Listings'),
              Tab(text: 'Reviews'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ActiveListingsTab(profile: profile),
                _ReviewsTab(reviews: profile.reviews),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveListingsTab extends StatelessWidget {
  final SellerProfileEntity profile;

  const _ActiveListingsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile.activeListings.isEmpty) {
      return const Center(
        child: Text(
          'No active listings right now.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: profile.activeListings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final listing = profile.activeListings[index];
        return NexusGlassCard(
          onTap: () => context.push('/nexus/listings/${listing.id}'),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 56,
                  height: 56,
                  color: AppColors.surfaceElevated,
                  child: listing.primaryImage != null
                      ? Image.network(
                          listing.primaryImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.memory,
                            color: AppColors.textMuted,
                          ),
                        )
                      : const Icon(Icons.memory, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(width: 12),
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
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${listing.price.toStringAsFixed(0)} EGP • ${listing.condition.label}',
                      style: const TextStyle(
                        color: AppColors.primaryCyan,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final List<ReviewEntity> reviews;

  const _ReviewsTab({required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const Center(
        child: Text(
          'No reviews yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return NexusGlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    review.reviewerName ?? 'Buyer',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        i < review.rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 16,
                        color: AppColors.stateWarning,
                      ),
                    ),
                  ),
                ],
              ),
              if (review.comment != null && review.comment!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  review.comment!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
              if (review.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: review.tags
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryCyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
