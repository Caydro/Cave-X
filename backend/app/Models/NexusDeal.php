<?php

namespace App\Models;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\MeetupStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class NexusDeal extends Model
{
    use HasFactory;

    protected $fillable = [
        'listing_id',
        'buyer_id',
        'seller_id',
        'offer_id',
        'agreed_price',
        'status',
        'handshake_code_hash',
        'handshake_expires_at',
        'handshake_attempts',
        'completed_at',
        'cancelled_by',
        'cancel_reason',
    ];

    protected $hidden = [
        'handshake_code_hash',
    ];

    protected function casts(): array
    {
        return [
            'agreed_price' => 'decimal:2',
            'status' => DealStatus::class,
            'handshake_expires_at' => 'datetime',
            'handshake_attempts' => 'integer',
            'completed_at' => 'datetime',
        ];
    }

    public function listing(): BelongsTo
    {
        return $this->belongsTo(NexusListing::class, 'listing_id');
    }

    public function buyer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'buyer_id');
    }

    public function seller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'seller_id');
    }

    public function offer(): BelongsTo
    {
        return $this->belongsTo(NexusOffer::class, 'offer_id');
    }

    public function cancelledByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'cancelled_by');
    }

    public function meetups(): HasMany
    {
        return $this->hasMany(NexusMeetup::class, 'deal_id');
    }

    public function activeMeetup(): HasOne
    {
        return $this->hasOne(NexusMeetup::class, 'deal_id')
            ->whereIn('status', [
                MeetupStatus::Proposed->value,
                MeetupStatus::Accepted->value,
            ])
            ->latestOfMany();
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(NexusReview::class, 'deal_id');
    }

    public function hasParticipant(int $userId): bool
    {
        return $this->buyer_id === $userId || $this->seller_id === $userId;
    }
}
