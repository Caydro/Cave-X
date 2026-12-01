<?php

namespace App\Modules\Compatibility\Rules;

final readonly class CompatibilityCheckResult
{
    public const STATUS_OK = 'ok';

    public const STATUS_WARNING = 'warning';

    public const STATUS_ERROR = 'error';

    public const STATUS_UNKNOWN = 'unknown';

    /**
     * @param  array<int, int>  $involvedComponents
     */
    public function __construct(
        public string $status,
        public string $code,
        public string $messageEn,
        public string $messageAr,
        public array $involvedComponents = [],
    ) {}

    /**
     * @return array{
     *     status: string,
     *     code: string,
     *     message_en: string,
     *     message_ar: string,
     *     involved_components: array<int, int>
     * }
     */
    public function toArray(): array
    {
        return [
            'status' => $this->status,
            'code' => $this->code,
            'message_en' => $this->messageEn,
            'message_ar' => $this->messageAr,
            'involved_components' => array_values(array_map('intval', $this->involvedComponents)),
        ];
    }
}
