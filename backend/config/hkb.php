<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Hardware Knowledge Base Versioning
    |--------------------------------------------------------------------------
    |
    | Increment scoring_version when changing normalization anchors or derived
    | score formulas so historical component_scores remain isolated.
    |
    */
    'scoring_version' => (int) env('HKB_SCORING_VERSION', 1),
    'ruleset_version' => (int) env('HKB_RULESET_VERSION', 1),
    'search_driver' => env('HKB_SEARCH_DRIVER', 'mysql'),

    'meilisearch' => [
        'host' => env('MEILISEARCH_HOST', 'http://127.0.0.1:7700'),
        'key' => env('MEILISEARCH_KEY'),
        'index' => env('HKB_MEILISEARCH_INDEX', 'hardware_components'),
    ],

    /*
    |--------------------------------------------------------------------------
    | Fixed 2015–Present Log-Normalization Reference Anchors
    |--------------------------------------------------------------------------
    |
    | Each metric defines [min, max] raw-value anchors representing the
    | 2015-era entry floor (0) through modern flagship ceiling (100).
    | ScoreNormalizer applies deterministic log-scaling and clamps to 0..100.
    |
    */
    'anchors' => [
        // CPU Metrics
        'cpu_single' => [
            'min' => 2.0,
            'max' => 12.0,
        ],
        'cpu_multi' => [
            'min' => 4.0,
            'max' => 260.0,
        ],
        'cpu_efficiency' => [
            'min' => 10.0,
            'max' => 500.0,
        ],

        // GPU Metrics
        'gpu_raster_1080' => [
            'min' => 0.5,
            'max' => 130.0,
        ],
        'gpu_raster_1440' => [
            'min' => 0.4,
            'max' => 150.0,
        ],
        'gpu_raster_4k' => [
            'min' => 0.3,
            'max' => 180.0,
        ],
        'gpu_raytracing' => [
            'min' => 10.0,
            'max' => 450.0,
        ],
        'gpu_compute' => [
            'min' => 0.5,
            'max' => 120.0,
        ],
        'gpu_encode' => [
            'min' => 0.5,
            'max' => 5.0,
        ],
        'vram_capacity' => [
            'min' => 1.0,
            'max' => 48.0,
        ],

        // RAM Metrics
        'ram_capacity' => [
            'min' => 4.0,
            'max' => 256.0,
        ],
        'ram_bandwidth' => [
            'min' => 12.0,
            'max' => 160.0,
        ],

        // Storage Metrics
        'storage_seq' => [
            'min' => 100.0,
            'max' => 15000.0,
        ],
        'storage_random' => [
            'min' => 100.0,
            'max' => 2000000.0,
        ],
        'storage_endurance' => [
            'min' => 50.0,
            'max' => 5000.0,
        ],
    ],
];
