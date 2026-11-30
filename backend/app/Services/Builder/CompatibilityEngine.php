<?php

namespace App\Services\Builder;

use App\Models\Product;
use Illuminate\Support\Collection;

class CompatibilityEngine
{
    /**
     * Validate a collection or keyed map of selected rig components.
     *
     * @param  array<string, Product|null>  $components  Keyed by slot: cpu, motherboard, ram, gpu, storage, psu, case, cooler
     * @return array{
     *     is_compatible: bool,
     *     total_price_piastres: int,
     *     total_tdp_watts: int,
     *     recommended_psu_watts: int,
     *     psu_load_percentage: int,
     *     populated_slots_count: int,
     *     checks: array<int, array{
     *         key: string,
     *         status: string, // pass, warning, error, info
     *         title: string,
     *         description: string
     *     }>
     * }
     */
    public function evaluate(array $components): array
    {
        $checks = [];
        $isCompatible = true;
        $totalPricePiastres = 0;
        $populatedCount = 0;

        /** @var Product|null $cpu */
        $cpu = $components['cpu'] ?? null;
        /** @var Product|null $motherboard */
        $motherboard = $components['motherboard'] ?? null;
        /** @var Product|null $ram */
        $ram = $components['ram'] ?? null;
        /** @var Product|null $gpu */
        $gpu = $components['gpu'] ?? null;
        /** @var Product|null $storage */
        $storage = $components['storage'] ?? null;
        /** @var Product|null $psu */
        $psu = $components['psu'] ?? null;
        /** @var Product|null $case */
        $case = $components['case'] ?? null;
        /** @var Product|null $cooler */
        $cooler = $components['cooler'] ?? null;

        // Calculate total price and count
        foreach ($components as $product) {
            if ($product instanceof Product) {
                $populatedCount++;
                $price = $product->sale_price_piastres ?? $product->base_price_piastres;
                $totalPricePiastres += $price;
            }
        }

        // 1. TDP Calculations
        $baseOverhead = 70; // Motherboard, RAM, SSD, Case fans
        $cpuTdp = 0;
        $gpuTdp = 0;

        if ($cpu) {
            $cpuTdp = (int) ($this->getAttribute($cpu, 'tdp_watts') ?? 105);
        }
        if ($gpu) {
            $gpuTdp = (int) ($this->getAttribute($gpu, 'tdp_watts') ?? 250);
        }

        $totalTdpWatts = ($cpu || $gpu) ? ($cpuTdp + $gpuTdp + $baseOverhead) : 0;
        $recommendedPsuWatts = (int) (ceil(($totalTdpWatts * 1.25) / 50) * 50);
        if ($recommendedPsuWatts < 550 && $totalTdpWatts > 0) {
            $recommendedPsuWatts = 550;
        }

        $psuWattage = $psu ? (int) ($this->getAttribute($psu, 'wattage') ?? 750) : 0;
        $psuLoadPercentage = 0;
        if ($psuWattage > 0 && $totalTdpWatts > 0) {
            $psuLoadPercentage = min(100, (int) round(($totalTdpWatts / $psuWattage) * 100));
        } elseif ($recommendedPsuWatts > 0 && $totalTdpWatts > 0) {
            $psuLoadPercentage = min(100, (int) round(($totalTdpWatts / $recommendedPsuWatts) * 100));
        }

        // 2. Check: CPU vs Motherboard Socket
        if ($cpu && $motherboard) {
            $cpuSocket = strtoupper(trim((string) $this->getAttribute($cpu, 'socket')));
            $mbSocket = strtoupper(trim((string) $this->getAttribute($motherboard, 'socket')));

            if ($cpuSocket && $mbSocket) {
                if ($cpuSocket === $mbSocket) {
                    $checks[] = [
                        'key' => 'socket',
                        'status' => 'pass',
                        'title' => "Socket Match: {$cpuSocket}",
                        'description' => "{$cpu->name_en} pinout natively supported by {$motherboard->name_en} VRM layout.",
                    ];
                } else {
                    $isCompatible = false;
                    $checks[] = [
                        'key' => 'socket',
                        'status' => 'error',
                        'title' => 'Socket Incompatibility',
                        'description' => "Incompatible socket: CPU requires {$cpuSocket} while Motherboard provides {$mbSocket}.",
                    ];
                }
            }
        }

        // 3. Check: Motherboard vs RAM Generation
        if ($motherboard && $ram) {
            $mbRam = strtoupper(trim((string) ($this->getAttribute($motherboard, 'ram_type') ?? 'DDR5')));
            $ramType = strtoupper(trim((string) ($this->getAttribute($ram, 'ram_type') ?? 'DDR5')));

            if ($mbRam === $ramType) {
                $checks[] = [
                    'key' => 'ram',
                    'status' => 'pass',
                    'title' => "Memory Generation: {$ramType}",
                    'description' => "{$ram->name_en} matches {$motherboard->name_en} {$mbRam} DIMM architecture.",
                ];
            } else {
                $isCompatible = false;
                $checks[] = [
                    'key' => 'ram',
                    'status' => 'error',
                    'title' => 'Memory Architecture Mismatch',
                    'description' => "Motherboard requires {$mbRam} memory but selected RAM module is {$ramType}.",
                ];
            }
        }

        // 4. Check: GPU Length vs Case Clearance
        if ($gpu && $case) {
            $gpuLength = (int) ($this->getAttribute($gpu, 'length_mm') ?? 300);
            $maxGpuLength = (int) ($this->getAttribute($case, 'max_gpu_length_mm') ?? 380);

            if ($gpuLength <= $maxGpuLength) {
                $checks[] = [
                    'key' => 'gpu_clearance',
                    'status' => 'pass',
                    'title' => 'GPU Clearance & Space Verified',
                    'description' => "{$gpuLength}mm card length fits within {$maxGpuLength}mm chassis clearance.",
                ];
            } else {
                $isCompatible = false;
                $checks[] = [
                    'key' => 'gpu_clearance',
                    'status' => 'error',
                    'title' => 'GPU Clearance Conflict',
                    'description' => "GPU length ({$gpuLength}mm) exceeds case max allowable length ({$maxGpuLength}mm).",
                ];
            }
        }

        // 5. Check: Power Supply Headroom
        if ($psu && $totalTdpWatts > 0) {
            $headroom = $psuWattage - $totalTdpWatts;
            if ($psuWattage < $totalTdpWatts) {
                $isCompatible = false;
                $checks[] = [
                    'key' => 'power',
                    'status' => 'error',
                    'title' => 'Critical Power Deficit',
                    'description' => "Selected PSU ({$psuWattage}W) cannot supply system TDP ({$totalTdpWatts}W). Risk of instant shutdown.",
                ];
            } elseif ($psuWattage < $recommendedPsuWatts) {
                $checks[] = [
                    'key' => 'power',
                    'status' => 'warning',
                    'title' => 'Low Power Safety Overhead',
                    'description' => "Selected PSU ({$psuWattage}W) leaves narrow headroom (+{$headroom}W). {$recommendedPsuWatts}W recommended for transient power spikes.",
                ];
            } else {
                $checks[] = [
                    'key' => 'power',
                    'status' => 'pass',
                    'title' => 'Power Supply Reserve Cleared',
                    'description' => "{$psuWattage}W Gold PSU leaves healthy +{$headroom}W headroom above estimated {$totalTdpWatts}W TDP.",
                ];
            }
        } elseif ($totalTdpWatts > 0) {
            $checks[] = [
                'key' => 'power',
                'status' => 'info',
                'title' => 'Estimated System TDP: '.$totalTdpWatts.'W',
                'description' => "Recommended PSU: {$recommendedPsuWatts}W or higher for stable overclocking & peak loads.",
            ];
        }

        // 6. Check: CPU Cooler Socket Support
        if ($cooler && $cpu) {
            $cpuSocket = strtoupper(trim((string) $this->getAttribute($cpu, 'socket')));
            $coolerSockets = strtoupper(trim((string) $this->getAttribute($cooler, 'supported_sockets')));

            if ($coolerSockets && $cpuSocket && ! str_contains($coolerSockets, $cpuSocket)) {
                $isCompatible = false;
                $checks[] = [
                    'key' => 'cooler_socket',
                    'status' => 'error',
                    'title' => 'Cooler Bracket Incompatible',
                    'description' => "Selected cooler does not include brackets for {$cpuSocket} socket.",
                ];
            } else {
                $checks[] = [
                    'key' => 'cooler_socket',
                    'status' => 'pass',
                    'title' => 'Cooling Clearance Verified',
                    'description' => "Cooler mounting mechanism is compatible with {$cpuSocket} socket.",
                ];
            }
        }

        return [
            'is_compatible' => $isCompatible,
            'total_price_piastres' => $totalPricePiastres,
            'total_tdp_watts' => $totalTdpWatts,
            'recommended_psu_watts' => $recommendedPsuWatts,
            'psu_load_percentage' => $psuLoadPercentage,
            'populated_slots_count' => $populatedCount,
            'checks' => $checks,
        ];
    }

    /**
     * Retrieve attribute value by key from Product's attributes relation.
     */
    protected function getAttribute(Product $product, string $key): ?string
    {
        if ($product->relationLoaded('attributes')) {
            $attr = $product->attributes->firstWhere('attribute_key', $key);

            return $attr?->attribute_value;
        }

        return $product->attributes()->where('attribute_key', $key)->value('attribute_value');
    }
}
