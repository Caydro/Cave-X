<?php

namespace App\Modules\HardwareCatalog\Import;

use DateTimeImmutable;

class UnitNormalizer
{
    private const CLOCK_MHZ_FIELDS = [
        'base_clock_mhz',
        'boost_clock_mhz',
    ];

    private const CAPACITY_GB_FIELDS = [
        'capacity_gb',
        'max_memory_gb',
    ];

    private const WATT_FIELDS = [
        'tdp_w',
        'max_turbo_power_w',
        'recommended_psu_w',
        'wattage',
        'tdp_rating_w',
    ];

    private const MM_FIELDS = [
        'length_mm',
        'height_mm',
        'radiator_size_mm',
        'fan_size_mm',
        'max_gpu_length_mm',
        'max_cooler_height_mm',
    ];

    private const MTS_FIELDS = [
        'speed_mts',
        'max_memory_speed_mts',
        'max_memory_speed',
    ];

    private const BOOLEAN_FIELDS = [
        'has_igpu',
        'is_mobile',
        'unlocked',
        'includes_cooler',
        'is_integrated',
        'ecc',
        'dram_cache',
    ];

    /**
     * Normalize unit-suffixed and formatted values in a raw CSV row into canonical DB units.
     *
     * @param  array<string, mixed>  $row
     * @return array<string, mixed>
     */
    public function normalize(string $typeCode, array $row): array
    {
        $normalized = [];

        foreach ($row as $key => $value) {
            $cleanKey = trim((string) $key);
            if ($cleanKey === '') {
                continue;
            }

            if (is_string($value)) {
                $value = trim($value);
                if ($value === '') {
                    $value = null;
                }
            }

            $normalized[$cleanKey] = $value;
        }

        if (isset($normalized['segment']) && is_string($normalized['segment'])) {
            $normalized['segment'] = strtolower($normalized['segment']);
        }

        if (isset($normalized['data_status']) && is_string($normalized['data_status'])) {
            $normalized['data_status'] = strtolower($normalized['data_status']);
        }

        if (
            (! isset($normalized['msrp_usd_cents']) || $normalized['msrp_usd_cents'] === null)
            && isset($normalized['msrp_usd'])
            && $normalized['msrp_usd'] !== null
        ) {
            $cents = $this->parseUsdToCents($normalized['msrp_usd']);
            if ($cents !== null) {
                $normalized['msrp_usd_cents'] = $cents;
            }
        }

        if (isset($normalized['release_date']) && is_string($normalized['release_date'])) {
            $parsedDate = $this->parseDate($normalized['release_date']);
            if ($parsedDate !== null) {
                $normalized['release_date'] = $parsedDate;
                if (! isset($normalized['release_year']) || $normalized['release_year'] === null) {
                    $normalized['release_year'] = (int) substr($parsedDate, 0, 4);
                }
            }
        }

        if (isset($normalized['release_year']) && $normalized['release_year'] !== null && is_numeric($normalized['release_year'])) {
            $normalized['release_year'] = (int) $normalized['release_year'];
        }

        foreach (self::CLOCK_MHZ_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeClockMhz($normalized[$field]) ?? $normalized[$field];
            }
        }

        foreach (self::CAPACITY_GB_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeCapacityGb($normalized[$field]) ?? $normalized[$field];
            }
        }

        if (array_key_exists('vram_gb', $normalized) && $normalized['vram_gb'] !== null) {
            $normalized['vram_gb'] = $this->normalizeVramGb($normalized['vram_gb']) ?? $normalized['vram_gb'];
        }

        if (array_key_exists('l3_cache_mb', $normalized) && $normalized['l3_cache_mb'] !== null) {
            $normalized['l3_cache_mb'] = $this->normalizeCacheMb($normalized['l3_cache_mb']) ?? $normalized['l3_cache_mb'];
        }

        foreach (self::WATT_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeWatts($normalized[$field]) ?? $normalized[$field];
            }
        }

        foreach (self::MM_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeMillimeters($normalized[$field]) ?? $normalized[$field];
            }
        }

        foreach (self::MTS_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeSpeedMts($normalized[$field]) ?? $normalized[$field];
            }
        }

        foreach (['seq_read_mbs', 'seq_write_mbs'] as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $normalized[$field] = $this->normalizeThroughputMbs($normalized[$field]) ?? $normalized[$field];
            }
        }

        if (array_key_exists('memory_bandwidth_gbs', $normalized) && $normalized['memory_bandwidth_gbs'] !== null) {
            $normalized['memory_bandwidth_gbs'] = $this->stripUnitFloat($normalized['memory_bandwidth_gbs'], ['gb/s', 'gbs']) ?? $normalized['memory_bandwidth_gbs'];
        }

        if (array_key_exists('size_in', $normalized) && $normalized['size_in'] !== null) {
            $normalized['size_in'] = $this->stripUnitFloat($normalized['size_in'], ['in', 'inch', 'inches', '"']) ?? $normalized['size_in'];
        }

        if (array_key_exists('response_ms', $normalized) && $normalized['response_ms'] !== null) {
            $normalized['response_ms'] = $this->stripUnitFloat($normalized['response_ms'], ['ms']) ?? $normalized['response_ms'];
        }

        if (array_key_exists('refresh_hz', $normalized) && $normalized['refresh_hz'] !== null) {
            $normalized['refresh_hz'] = $this->stripUnitInt($normalized['refresh_hz'], ['hz']) ?? $normalized['refresh_hz'];
        }

        if (array_key_exists('voltage', $normalized) && $normalized['voltage'] !== null) {
            $normalized['voltage'] = $this->stripUnitFloat($normalized['voltage'], ['v', 'volt', 'volts']) ?? $normalized['voltage'];
        }

        if (array_key_exists('process_nm', $normalized) && $normalized['process_nm'] !== null) {
            $normalized['process_nm'] = $this->stripUnitInt($normalized['process_nm'], ['nm']) ?? $normalized['process_nm'];
        }

        if (array_key_exists('memory_bus_bit', $normalized) && $normalized['memory_bus_bit'] !== null) {
            $normalized['memory_bus_bit'] = $this->stripUnitInt($normalized['memory_bus_bit'], ['-bit', 'bit', 'bits']) ?? $normalized['memory_bus_bit'];
        }

        if (array_key_exists('endurance_tbw', $normalized) && $normalized['endurance_tbw'] !== null) {
            $normalized['endurance_tbw'] = $this->stripUnitInt($normalized['endurance_tbw'], ['tbw']) ?? $normalized['endurance_tbw'];
        }

        foreach (self::BOOLEAN_FIELDS as $field) {
            if (array_key_exists($field, $normalized) && $normalized[$field] !== null) {
                $bool = $this->normalizeBoolean($normalized[$field]);
                if ($bool !== null) {
                    $normalized[$field] = $bool;
                }
            }
        }

        if ($typeCode === 'cpu' && isset($normalized['memory_types']) && is_string($normalized['memory_types'])) {
            $parts = array_filter(array_map(
                static fn (string $item) => strtoupper(trim($item)),
                explode(',', $normalized['memory_types'])
            ));
            $normalized['memory_types'] = implode(',', $parts);
        }

        if ($typeCode === 'ram' && isset($normalized['form_factor']) && is_string($normalized['form_factor'])) {
            $normalized['form_factor'] = strtoupper($normalized['form_factor']);
        }

        if (in_array($typeCode, ['storage', 'cooler'], true) && isset($normalized['kind']) && is_string($normalized['kind'])) {
            $normalized['kind'] = strtolower($normalized['kind']);
        }

        return $normalized;
    }

    public function normalizeClockMhz(mixed $value): ?int
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (int) round((float) $value);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(ghz|mhz)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return $unit === 'ghz'
                ? (int) round($num * 1000)
                : (int) round($num);
        }

        return null;
    }

    public function normalizeCapacityGb(mixed $value): ?int
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (int) round((float) $value);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(tib|tb|gib|gb|mb)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return match ($unit) {
                'tb' => (int) round($num * 1000),
                'tib' => (int) round($num * 1024),
                'gb', 'gib' => (int) round($num),
                'mb' => (int) round($num / 1000),
                default => null,
            };
        }

        return null;
    }

    public function normalizeVramGb(mixed $value): ?float
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return round((float) $value, 1);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(tb|gb|mb)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return match ($unit) {
                'tb' => round($num * 1000, 1),
                'gb' => round($num, 1),
                'mb' => round($num / 1024, 1),
                default => null,
            };
        }

        return null;
    }

    public function normalizeCacheMb(mixed $value): ?float
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return round((float) $value, 2);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(gb|mb|kb)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return match ($unit) {
                'gb' => round($num * 1024, 2),
                'mb' => round($num, 2),
                'kb' => round($num / 1024, 2),
                default => null,
            };
        }

        return null;
    }

    public function normalizeWatts(mixed $value): ?int
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (int) round((float) $value);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(kw|w)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return $unit === 'kw'
                ? (int) round($num * 1000)
                : (int) round($num);
        }

        return null;
    }

    public function normalizeMillimeters(mixed $value): ?int
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (int) round((float) $value);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(cm|mm)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return $unit === 'cm'
                ? (int) round($num * 10)
                : (int) round($num);
        }

        return null;
    }

    public function normalizeSpeedMts(mixed $value): ?int
    {
        return $this->stripUnitInt($value, ['mt/s', 'mts', 'mhz']);
    }

    public function normalizeThroughputMbs(mixed $value): ?int
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (int) round((float) $value);
        }

        if (! is_string($value)) {
            return null;
        }

        if (preg_match('/^([0-9]+(?:\.[0-9]+)?)\s*(gb\/s|gbs|mb\/s|mbs)$/i', trim($value), $matches)) {
            $num = (float) $matches[1];
            $unit = strtolower($matches[2]);

            return str_starts_with($unit, 'gb')
                ? (int) round($num * 1000)
                : (int) round($num);
        }

        return null;
    }

    public function normalizeBoolean(mixed $value): ?bool
    {
        if (is_bool($value)) {
            return $value;
        }

        if (is_int($value)) {
            return match ($value) {
                1 => true,
                0 => false,
                default => null,
            };
        }

        if (! is_string($value)) {
            return null;
        }

        return match (strtolower(trim($value))) {
            'true', '1', 'yes', 'y' => true,
            'false', '0', 'no', 'n' => false,
            default => null,
        };
    }

    private function parseUsdToCents(mixed $value): ?int
    {
        if (! is_string($value) && ! is_numeric($value)) {
            return null;
        }

        $cleaned = str_replace(['$', ',', 'USD', 'usd', ' '], '', (string) $value);
        if (! is_numeric($cleaned)) {
            return null;
        }

        return (int) round(((float) $cleaned) * 100);
    }

    private function parseDate(string $value): ?string
    {
        $dt = DateTimeImmutable::createFromFormat('!Y-m-d', $value);
        if ($dt !== false && $dt->format('Y-m-d') === $value) {
            return $value;
        }

        $timestamp = strtotime($value);
        if ($timestamp === false) {
            return null;
        }

        return date('Y-m-d', $timestamp);
    }

    /**
     * @param  string[]  $units
     */
    private function stripUnitInt(mixed $value, array $units): ?int
    {
        $float = $this->stripUnitFloat($value, $units);

        return $float !== null ? (int) round($float) : null;
    }

    /**
     * @param  string[]  $units
     */
    private function stripUnitFloat(mixed $value, array $units): ?float
    {
        if (is_int($value) || is_float($value) || (is_string($value) && is_numeric($value))) {
            return (float) $value;
        }

        if (! is_string($value)) {
            return null;
        }

        $escaped = array_map(static fn (string $u) => preg_quote($u, '/'), $units);
        $pattern = '/^([0-9]+(?:\.[0-9]+)?)\s*(?:'.implode('|', $escaped).')$/i';

        if (preg_match($pattern, trim($value), $matches)) {
            return (float) $matches[1];
        }

        return null;
    }
}
