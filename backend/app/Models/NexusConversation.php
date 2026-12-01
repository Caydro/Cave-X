<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class NexusConversation extends Model
{
    use HasFactory;

    protected $fillable = [
        'listing_id',
        'buyer_id',
        'seller_id',
        'last_message_id',
        'last_message_at',
        'buyer_last_read_at',
        'seller_last_read_at',
        'buyer_unread_count',
        'seller_unread_count',
    ];

    protected function casts(): array
    {
        return [
            'last_message_at' => 'datetime',
            'buyer_last_read_at' => 'datetime',
            'seller_last_read_at' => 'datetime',
            'buyer_unread_count' => 'integer',
            'seller_unread_count' => 'integer',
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

    public function messages(): HasMany
    {
        return $this->hasMany(NexusMessage::class, 'conversation_id');
    }

    public function lastMessage(): BelongsTo
    {
        return $this->belongsTo(NexusMessage::class, 'last_message_id');
    }

    public function hasParticipant(int $userId): bool
    {
        return $this->buyer_id === $userId || $this->seller_id === $userId;
    }

    public function unreadCountFor(int $userId): int
    {
        if ($this->buyer_id === $userId) {
            return (int) $this->buyer_unread_count;
        }

        if ($this->seller_id === $userId) {
            return (int) $this->seller_unread_count;
        }

        return 0;
    }
}
