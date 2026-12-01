<?php

namespace App\Modules\HardwareCatalog\Models;

use App\Modules\Scoring\Models\ComponentScore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class HardwareComponent extends Model
{
    use SoftDeletes;

    protected $table = 'hardware_components';

    protected $fillable = [
        'type_id',
        'manufacturer_id',
        'family',
        'model',
        'display_name',
        'slug',
        'codename',
        'architecture',
        'segment',
        'release_date',
        'release_year',
        'msrp_usd_cents',
        'predecessor_id',
        'successor_id',
        'image_path',
        'list_summary_json',
        'specs_json',
        'completeness_score',
        'data_status',
        'source_id',
        'verified_at',
    ];

    protected function casts(): array
    {
        return [
            'type_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_date' => 'date',
            'release_year' => 'integer',
            'msrp_usd_cents' => 'integer',
            'predecessor_id' => 'integer',
            'successor_id' => 'integer',
            'list_summary_json' => 'array',
            'specs_json' => 'array',
            'completeness_score' => 'integer',
            'source_id' => 'integer',
            'verified_at' => 'datetime',
        ];
    }

    /**
     * Map component type codes to their typed spec relation name.
     */
    public const TYPE_SPEC_RELATIONS = [
        'cpu' => 'cpuSpec',
        'gpu' => 'gpuSpec',
        'motherboard' => 'motherboardSpec',
        'ram' => 'ramSpec',
        'storage' => 'storageSpec',
        'psu' => 'psuSpec',
        'case' => 'caseSpec',
        'cooler' => 'coolerSpec',
        'monitor' => 'monitorSpec',
        'laptop' => 'laptopModel',
    ];

    /**
     * Map component type codes to their typed spec model class.
     */
    public const TYPE_SPEC_CLASSES = [
        'cpu' => CpuSpec::class,
        'gpu' => GpuSpec::class,
        'motherboard' => MotherboardSpec::class,
        'ram' => RamSpec::class,
        'storage' => StorageSpec::class,
        'psu' => PsuSpec::class,
        'case' => CaseSpec::class,
        'cooler' => CoolerSpec::class,
        'monitor' => MonitorSpec::class,
        'laptop' => LaptopModel::class,
    ];

    public function type(): BelongsTo
    {
        return $this->belongsTo(ComponentType::class, 'type_id');
    }

    public function manufacturer(): BelongsTo
    {
        return $this->belongsTo(Manufacturer::class, 'manufacturer_id');
    }

    public function source(): BelongsTo
    {
        return $this->belongsTo(DataSource::class, 'source_id');
    }

    public function predecessor(): BelongsTo
    {
        return $this->belongsTo(self::class, 'predecessor_id');
    }

    public function successor(): BelongsTo
    {
        return $this->belongsTo(self::class, 'successor_id');
    }

    public function aliases(): HasMany
    {
        return $this->hasMany(ComponentAlias::class, 'component_id');
    }

    public function storeLinks(): HasMany
    {
        return $this->hasMany(StoreProductHardwareLink::class, 'hardware_component_id');
    }

    public function scores(): HasMany
    {
        return $this->hasMany(ComponentScore::class, 'component_id');
    }

    public function cpuSpec(): HasOne
    {
        return $this->hasOne(CpuSpec::class, 'component_id');
    }

    public function gpuSpec(): HasOne
    {
        return $this->hasOne(GpuSpec::class, 'component_id');
    }

    public function motherboardSpec(): HasOne
    {
        return $this->hasOne(MotherboardSpec::class, 'component_id');
    }

    public function ramSpec(): HasOne
    {
        return $this->hasOne(RamSpec::class, 'component_id');
    }

    public function storageSpec(): HasOne
    {
        return $this->hasOne(StorageSpec::class, 'component_id');
    }

    public function psuSpec(): HasOne
    {
        return $this->hasOne(PsuSpec::class, 'component_id');
    }

    public function caseSpec(): HasOne
    {
        return $this->hasOne(CaseSpec::class, 'component_id');
    }

    public function coolerSpec(): HasOne
    {
        return $this->hasOne(CoolerSpec::class, 'component_id');
    }

    public function monitorSpec(): HasOne
    {
        return $this->hasOne(MonitorSpec::class, 'component_id');
    }

    public function laptopModel(): HasOne
    {
        return $this->hasOne(LaptopModel::class, 'component_id');
    }

    public function resolveTypeCode(): ?string
    {
        if ($this->relationLoaded('type') && $this->type) {
            return $this->type->code;
        }

        if ($this->type_id) {
            return ComponentType::query()->whereKey($this->type_id)->value('code');
        }

        return null;
    }

    public function resolveTypedSpec(): ?Model
    {
        $code = $this->resolveTypeCode();
        if (! $code || ! isset(self::TYPE_SPEC_RELATIONS[$code])) {
            return null;
        }

        $relation = self::TYPE_SPEC_RELATIONS[$code];

        return $this->relationLoaded($relation)
            ? $this->getRelation($relation)
            : $this->{$relation}()->first();
    }
}
