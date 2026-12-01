<?php

namespace App\Modules\HardwareCatalog\Contracts;

use App\Modules\HardwareCatalog\Models\HardwareComponent;
use Illuminate\Support\Collection;

interface HardwareSearchInterface
{
    /**
     * Search hardware components by query string, optionally filtered by type code.
     *
     * @return array{
     *     items: Collection<int, HardwareComponent>,
     *     meta: array{
     *         next_cursor: string|null,
     *         prev_cursor: string|null,
     *         has_more: bool,
     *         limit: int
     *     }
     * }
     */
    public function search(
        string $query,
        ?string $typeCode = null,
        ?string $cursor = null,
        int $limit = 20,
    ): array;
}
