<?php

namespace App\Modules\Reports\Models;

use App\Models\User;
use App\Modules\HardwareCatalog\Models\LaptopConfiguration;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class UserBuild extends Model
{
    protected $table = 'user_builds';

    protected $fillable = [
        'user_id',
        'name',
        'kind',
        'laptop_configuration_id',
        'share_token',
        'is_public',
    ];

    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'laptop_configuration_id' => 'integer',
            'is_public' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function laptopConfiguration(): BelongsTo
    {
        return $this->belongsTo(LaptopConfiguration::class, 'laptop_configuration_id');
    }

    public function items(): HasMany
    {
        return $this->hasMany(UserBuildItem::class, 'build_id');
    }

    public function reports(): HasMany
    {
        return $this->hasMany(BuildReport::class, 'build_id');
    }
}
