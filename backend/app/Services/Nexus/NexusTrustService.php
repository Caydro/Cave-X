<?php

namespace App\Services\Nexus;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\ReportReason;
use App\Models\NexusBlock;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusMessage;
use App\Models\NexusReport;
use App\Models\NexusReview;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

class NexusTrustService
{
    private const AUTO_PAUSE_REPORT_THRESHOLD = 3;

    /**
     * @var array<string, class-string<Model>>
     */
    private const REPORTABLE_MAP = [
        'listing' => NexusListing::class,
        'user' => User::class,
        'message' => NexusMessage::class,
    ];

    /**
     * @param  array<string, mixed>  $data
     */
    public function createReview(NexusDeal $deal, User $reviewer, array $data): NexusReview
    {
        if ($deal->status !== DealStatus::Completed) {
            throw new InvalidArgumentException('Reviews can only be submitted for completed deals.');
        }

        if (! $deal->hasParticipant($reviewer->id)) {
            throw new InvalidArgumentException('Only deal participants can submit a review.');
        }

        $alreadyReviewed = NexusReview::query()
            ->where('deal_id', $deal->id)
            ->where('reviewer_id', $reviewer->id)
            ->exists();

        if ($alreadyReviewed) {
            throw new InvalidArgumentException('You have already reviewed this deal.');
        }

        $revieweeId = $reviewer->id === $deal->buyer_id
            ? $deal->seller_id
            : $deal->buyer_id;

        $review = NexusReview::create([
            'deal_id' => $deal->id,
            'reviewer_id' => $reviewer->id,
            'reviewee_id' => $revieweeId,
            'rating' => (int) $data['rating'],
            'comment' => $data['comment'] ?? null,
            'tags' => $data['tags'] ?? [],
            'published_at' => now(),
        ]);

        return $review->load('reviewer:id,name');
    }

    /**
     * @return array{paginator: LengthAwarePaginator, average_rating: float, total_reviews: int}
     */
    public function listUserReviews(User $user, int $perPage = 15): array
    {
        $baseQuery = NexusReview::query()
            ->where('reviewee_id', $user->id)
            ->whereNotNull('published_at');

        $total = (clone $baseQuery)->count();
        $average = $total > 0 ? round((float) (clone $baseQuery)->avg('rating'), 2) : 0.0;

        $paginator = $baseQuery
            ->with('reviewer:id,name')
            ->orderByDesc('published_at')
            ->orderByDesc('id')
            ->paginate(max(1, min($perPage, 50)));

        return [
            'paginator' => $paginator,
            'average_rating' => $average,
            'total_reviews' => $total,
        ];
    }

    /**
     * @return array<string, mixed>
     */
    public function getPublicProfile(User $user, ?User $viewer = null): array
    {
        $reviewStats = NexusReview::query()
            ->where('reviewee_id', $user->id)
            ->whereNotNull('published_at')
            ->selectRaw('COUNT(*) as total_reviews, COALESCE(AVG(rating), 0) as avg_rating')
            ->first();

        $completedDealsCount = NexusDeal::query()
            ->where('status', DealStatus::Completed->value)
            ->where(function ($q) use ($user): void {
                $q->where('seller_id', $user->id)
                    ->orWhere('buyer_id', $user->id);
            })
            ->count();

        $activeListingsQuery = NexusListing::query()
            ->where('user_id', $user->id)
            ->where('status', ListingStatus::Active->value)
            ->with('seller:id,name')
            ->latest();

        $activeListingsCount = (clone $activeListingsQuery)->count();
        $activeListings = $activeListingsQuery->limit(10)->get();

        $isBlocked = $viewer !== null && NexusBlock::query()
            ->where('blocker_id', $viewer->id)
            ->where('blocked_id', $user->id)
            ->exists();

        return [
            'id' => $user->id,
            'name' => $user->name,
            'joined_at' => $user->created_at?->toIso8601String(),
            'rating_avg' => round((float) ($reviewStats->avg_rating ?? 0), 2),
            'reviews_count' => (int) ($reviewStats->total_reviews ?? 0),
            'completed_deals_count' => $completedDealsCount,
            'active_listings_count' => $activeListingsCount,
            'active_listings' => $activeListings,
            'is_blocked' => $isBlocked,
        ];
    }

    public function blockUser(User $blocker, User $blocked): NexusBlock
    {
        if ($blocker->id === $blocked->id) {
            throw new InvalidArgumentException('You cannot block yourself.');
        }

        return NexusBlock::query()->firstOrCreate([
            'blocker_id' => $blocker->id,
            'blocked_id' => $blocked->id,
        ]);
    }

    public function unblockUser(User $blocker, User $blocked): void
    {
        NexusBlock::query()
            ->where('blocker_id', $blocker->id)
            ->where('blocked_id', $blocked->id)
            ->delete();
    }

    public function isBlockedBetween(int $userAId, int $userBId): bool
    {
        return NexusBlock::query()
            ->where(function ($q) use ($userAId, $userBId): void {
                $q->where('blocker_id', $userAId)->where('blocked_id', $userBId);
            })
            ->orWhere(function ($q) use ($userAId, $userBId): void {
                $q->where('blocker_id', $userBId)->where('blocked_id', $userAId);
            })
            ->exists();
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array{report: NexusReport, listing_paused: bool}
     */
    public function createReport(User $reporter, array $data): array
    {
        $typeKey = $data['reportable_type'];
        $modelClass = self::REPORTABLE_MAP[$typeKey] ?? null;

        if (! $modelClass) {
            throw new InvalidArgumentException('Invalid reportable type.');
        }

        $target = $modelClass::query()->find($data['reportable_id']);

        if (! $target) {
            throw new InvalidArgumentException('Reported target not found.', 404);
        }

        return DB::transaction(function () use ($reporter, $modelClass, $target, $data): array {
            $report = NexusReport::create([
                'reporter_id' => $reporter->id,
                'reportable_type' => $modelClass,
                'reportable_id' => $target->getKey(),
                'reason' => ReportReason::from($data['reason']),
                'details' => $data['details'] ?? null,
                'status' => 'pending',
            ]);

            $listingPaused = false;

            if ($target instanceof NexusListing) {
                $uniqueReportersCount = NexusReport::query()
                    ->where('reportable_type', NexusListing::class)
                    ->where('reportable_id', $target->id)
                    ->where('created_at', '>=', now()->subHours(24))
                    ->distinct('reporter_id')
                    ->count('reporter_id');

                if (
                    $uniqueReportersCount >= self::AUTO_PAUSE_REPORT_THRESHOLD
                    && in_array($target->status, [ListingStatus::Active, ListingStatus::Reserved], true)
                ) {
                    $target->update([
                        'status' => ListingStatus::Paused,
                    ]);
                    $listingPaused = true;
                }
            }

            return [
                'report' => $report,
                'listing_paused' => $listingPaused,
            ];
        });
    }
}
