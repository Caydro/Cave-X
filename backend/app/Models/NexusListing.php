<?php

namespace App\Models;

use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class NexusListing extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'user_id',
        'title',
        'slug',
        'description',
        'category',
        'condition',
        'status',
        'price',
        'is_negotiable',
        'city',
        'governorate',
        'specs',
        'images',
        'views_count',
        'sold_at',
    ];

    protected function casts(): array
    {
        return [
            'category' => ListingCategory::class,
            'condition' => ListingCondition::class,
            'status' => ListingStatus::class,
            'price' => 'decimal:2',
            'is_negotiable' => 'boolean',
            'specs' => 'array',
            'images' => 'array',
            'views_count' => 'integer',
            'sold_at' => 'datetime',
        ];
    }

    public function seller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function offers(): HasMany
    {
        return $this->hasMany(NexusOffer::class, 'listing_id');
    }

    public function bookmarks(): HasMany
    {
        return $this->hasMany(NexusListingBookmark::class, 'listing_id');
    }
}
