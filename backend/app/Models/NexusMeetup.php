<?php

namespace App\Models;

use App\Enums\Nexus\MeetupStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class NexusMeetup extends Model
{
    use HasFactory;

    protected $fillable = [
        'deal_id',
        'proposed_by',
        'safe_spot_id',
        'place_name',
        'address',
        'lat',
        'lng',
        'scheduled_at',
        'note',
        'status',
        'buyer_arrived_at',
        'seller_arrived_at',
    ];

    protected function casts(): array
    {
        return [
            'lat' => 'float',
            'lng' => 'float',
            'scheduled_at' => 'datetime',
            'status' => MeetupStatus::class,
            'buyer_arrived_at' => 'datetime',
            'seller_arrived_at' => 'datetime',
        ];
    }

    public function deal(): BelongsTo
    {
        return $this->belongsTo(NexusDeal::class, 'deal_id');
    }

    public function proposer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'proposed_by');
    }

    public function safeSpot(): BelongsTo
    {
        return $this->belongsTo(SafeMeetupSpot::class, 'safe_spot_id');
    }
}
