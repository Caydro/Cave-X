<?php

namespace App\Models;

use App\Enums\Nexus\OfferStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class NexusOffer extends Model
{
    use HasFactory;

    protected $fillable = [
        'listing_id',
        'buyer_id',
        'conversation_id',
        'parent_offer_id',
        'offered_by',
        'amount',
        'message',
        'status',
        'responded_at',
    ];

    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'status' => OfferStatus::class,
            'responded_at' => 'datetime',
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

    public function offeredBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'offered_by');
    }

    public function conversation(): BelongsTo
    {
        return $this->belongsTo(NexusConversation::class, 'conversation_id');
    }

    public function parentOffer(): BelongsTo
    {
        return $this->belongsTo(self::class, 'parent_offer_id');
    }

    public function deal(): HasOne
    {
        return $this->hasOne(NexusDeal::class, 'offer_id');
    }

    public function proposerId(): int
    {
        return (int) ($this->offered_by ?? $this->buyer_id);
    }
}
