<?php

namespace App\Modules\HardwareCatalog\Models;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ImportBatch extends Model
{
    protected $table = 'import_batches';

    protected $fillable = [
        'source_id',
        'type_code',
        'file_name',
        'status',
        'total_rows',
        'inserted',
        'updated',
        'skipped',
        'failed',
        'error_report_path',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'source_id' => 'integer',
            'total_rows' => 'integer',
            'inserted' => 'integer',
            'updated' => 'integer',
            'skipped' => 'integer',
            'failed' => 'integer',
            'created_by' => 'integer',
        ];
    }

    public function source(): BelongsTo
    {
        return $this->belongsTo(DataSource::class, 'source_id');
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
