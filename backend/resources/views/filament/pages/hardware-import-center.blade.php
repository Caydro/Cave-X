<x-filament-panels::page>
    <div class="space-y-6">
        <form wire:submit="runDryRun" class="space-y-4">
            {{ $this->form }}

            <div class="flex flex-wrap items-center gap-3">
                <x-filament::button type="submit" color="gray" icon="heroicon-o-beaker">
                    Dry Run Preview
                </x-filament::button>

                <x-filament::button type="button" wire:click="confirmImport" color="primary" icon="heroicon-o-check-circle">
                    Confirm Import
                </x-filament::button>
            </div>
        </form>

        @if ($dryRunResult)
            <x-filament::section heading="Dry Run Preview">
                <div class="grid grid-cols-2 gap-4 sm:grid-cols-5">
                    <div>
                        <div class="text-xs text-gray-500">Total Rows</div>
                        <div class="text-lg font-semibold">{{ $dryRunResult['total_rows'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Inserted</div>
                        <div class="text-lg font-semibold text-success-600">{{ $dryRunResult['inserted'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Updated</div>
                        <div class="text-lg font-semibold text-primary-600">{{ $dryRunResult['updated'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Skipped</div>
                        <div class="text-lg font-semibold">{{ $dryRunResult['skipped'] }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-gray-500">Failed</div>
                        <div class="text-lg font-semibold text-danger-600">{{ $dryRunResult['failed'] }}</div>
                    </div>
                </div>

                @if (! empty($dryRunResult['error_report_path']))
                    <div class="mt-4">
                        <x-filament::button type="button" wire:click="downloadDryRunErrors" color="danger" size="sm" icon="heroicon-o-arrow-down-tray">
                            Download Error CSV
                        </x-filament::button>
                    </div>
                @endif
            </x-filament::section>
        @endif

        <x-filament::section heading="Recent Import Batches">
            {{ $this->table }}
        </x-filament::section>
    </div>
</x-filament-panels::page>
