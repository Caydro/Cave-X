<?php

namespace App\Modules\Scoring\Services;

use InvalidArgumentException;

class ScoreNormalizer
{
    /**
     * Deterministic log-scaling of a raw metric value to 0..100 against fixed anchors.
     */
    public function normalize(float $rawValue, float $minAnchor, float $maxAnchor): float
    {
        if ($minAnchor <= 0.0 || $maxAnchor <= $minAnchor) {
            throw new InvalidArgumentException(
                "Invalid normalization anchors: min={$minAnchor}, max={$maxAnchor}."
            );
        }

        if ($rawValue <= $minAnchor) {
            return 0.0;
        }

        if ($rawValue >= $maxAnchor) {
            return 100.0;
        }

        $scaled = (log($rawValue) - log($minAnchor)) / (log($maxAnchor) - log($minAnchor)) * 100.0;

        return round(max(0.0, min(100.0, $scaled)), 2);
    }

    /**
     * Normalize a raw value using the configured anchors for a metric key.
     */
    public function normalizeMetric(string $metricKey, float $rawValue): ?float
    {
        $anchor = config("hkb.anchors.{$metricKey}");

        if (! is_array($anchor) || ! isset($anchor['min'], $anchor['max'])) {
            return null;
        }

        return $this->normalize($rawValue, (float) $anchor['min'], (float) $anchor['max']);
    }
}
