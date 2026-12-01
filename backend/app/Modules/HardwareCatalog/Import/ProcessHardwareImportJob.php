<?php

namespace App\Modules\HardwareCatalog\Import;

use App\Modules\HardwareCatalog\Models\ImportBatch;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Throwable;

class ProcessHardwareImportJob implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly int $importBatchId,
        public readonly string $filePath,
        public readonly bool $dryRun = false,
        public readonly int $chunkSize = 500,
    ) {}

    public function handle(HardwareCsvImporter $importer): void
    {
        $batch = ImportBatch::query()->findOrFail($this->importBatchId);
        $batch->update(['status' => 'importing']);

        try {
            $importer->import(
                filePath: $this->filePath,
                typeCode: $batch->type_code,
                sourceId: $batch->source_id,
                dryRun: $this->dryRun,
                batch: $batch,
                chunkSize: $this->chunkSize,
            );
        } catch (Throwable $e) {
            $batch->update(['status' => 'failed']);
            throw $e;
        }
    }
}
