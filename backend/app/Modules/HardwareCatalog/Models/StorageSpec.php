<?php

namespace App\Modules\HardwareCatalog\Models;

class StorageSpec extends TypedSpecModel
{
    protected $table = 'storage_specs';

    protected $fillable = [
        'component_id',
        'manufacturer_id',
        'release_year',
        'kind',
        'interface',
        'form_factor',
        'capacity_gb',
        'seq_read_mbs',
        'seq_write_mbs',
        'rand_read_iops',
        'rand_write_iops',
        'endurance_tbw',
        'dram_cache',
        'pcie_version',
    ];

    protected function casts(): array
    {
        return [
            'component_id' => 'integer',
            'manufacturer_id' => 'integer',
            'release_year' => 'integer',
            'capacity_gb' => 'integer',
            'seq_read_mbs' => 'integer',
            'seq_write_mbs' => 'integer',
            'rand_read_iops' => 'integer',
            'rand_write_iops' => 'integer',
            'endurance_tbw' => 'integer',
            'dram_cache' => 'boolean',
            'pcie_version' => 'float',
        ];
    }
}
