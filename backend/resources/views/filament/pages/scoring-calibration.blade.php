<x-filament-panels::page>
    <div class="space-y-6">
        <form wire:submit="previewShifts" class="space-y-4">
            {{ $this->form }}

            <div class="flex flex-wrap items-center gap-3">
                <x-filament::button type="submit" color="gray" icon="heroicon-o-beaker">
                    Preview Score Shifts
                </x-filament::button>

                <x-filament::button type="button" wire:click="runRecalculation" color="primary" icon="heroicon-o-arrow-path">
                    Recalculate Scores
                </x-filament::button>
            </div>
        </form>

        @if ($lastRecalculation)
            <x-filament::section heading="Last Recalculation Summary">
                <div class="grid grid-cols-1 gap-4 sm:grid-cols-3">
                    <div>
                        <div class="text-xs text-gray-500">Scoring Version</div>
                        <div class="text-lg font-semibold">v{{ $lastRecalculation['scoring_version'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Components Processed</div>
                        <div class="text-lg font-semibold">{{ $lastRecalculation['processed'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Scores Written</div>
                        <div class="text-lg font-semibold text-success-600">{{ $lastRecalculation['scores_written'] }}</div>
                    </div>
                </div>
            </x-filament::section>
        @endif

        @if (count($previewRows) > 0)
            <x-filament::section heading="Sample Score Shift Preview">
                <div class="overflow-x-auto">
                    <table class="w-full text-left text-sm">
                        <thead class="border-b border-gray-200 dark:border-gray-700 text-xs uppercase text-gray-500">
                            <tr>
                                <th class="py-2 pr-4">Component</th>
                                <th class="py-2 pr-4">Type</th>
                                <th class="py-2 pr-4">Metric</th>
                                <th class="py-2 pr-4 text-right">Current</th>
                                <th class="py-2 pr-4 text-right">Projected</th>
                                <th class="py-2 pr-4 text-right">Delta</th>
                                <th class="py-2">Confidence</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-100 dark:divide-gray-800">
                            @foreach ($previewRows as $row)
                                <tr>
                                    <td class="py-2 pr-4 font-medium">{{ $row['component'] }}</td>
                                    <td class="py-2 pr-4">{{ $row['type'] }}</td>
                                    <td class="py-2 pr-4 font-mono text-xs">{{ $row['metric_key'] }}</td>
                                    <td class="py-2 pr-4 text-right">
                                        {{ $row['current_score'] !== null ? number_format($row['current_score'], 2) : '—' }}
                                    </td>
                                    <td class="py-2 pr-4 text-right font-semibold">
                                        {{ number_format($row['projected_score'], 2) }}
                                    </td>
                                    <td class="py-2 pr-4 text-right">
                                        @if ($row['delta'] === null)
                                            —
                                        @elseif ($row['delta'] > 0)
                                            <span class="text-success-600">+{{ number_format($row['delta'], 2) }}</span>
                                        @elseif ($row['delta'] < 0)
                                            <span class="text-danger-600">{{ number_format($row['delta'], 2) }}</span>
                                        @else
                                            0.00
                                        @endif
                                    </td>
                                    <td class="py-2 text-xs text-gray-500">{{ $row['confidence'] }}</td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            </x-filament::section>
        @endif
    </div>
</x-filament-panels::page>
