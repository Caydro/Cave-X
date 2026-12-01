<?php

namespace App\Modules\HardwareCatalog\Import;

readonly class ImportResult
{
    /**
     * @param  array<int, array{row: int, errors: string[], raw: array<string, mixed>}>  $errors
     */
    public function __construct(
        public int $totalRows,
        public int $inserted,
        public int $updated,
        public int $skipped,
        public int $failed,
        public string $status,
        public ?string $errorReportPath = null,
        public array $errors = [],
    ) {}

    /**
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'total_rows' => $this->totalRows,
            'inserted' => $this->inserted,
            'updated' => $this->updated,
            'skipped' => $this->skipped,
            'failed' => $this->failed,
            'status' => $this->status,
            'error_report_path' => $this->errorReportPath,
        ];
    }
}
