<?php

namespace Tests\Feature;

use App\Filament\Pages\HardwareImportCenter;
use App\Filament\Resources\HardwareCatalog\DataSources\DataSourceResource;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\HardwareComponentResource;
use App\Filament\Resources\HardwareCatalog\HardwareComponents\Pages\ListHardwareComponents;
use App\Filament\Resources\HardwareCatalog\Manufacturers\ManufacturerResource;
use App\Models\User;
use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\HardwareComponent;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use Database\Seeders\HardwareBaseSeeder;
use Database\Seeders\RolesAndPermissionsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class HardwareFilamentAdminTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RolesAndPermissionsSeeder::class);
        $this->seed(HardwareBaseSeeder::class);
        $this->admin = User::factory()->create();
        $this->admin->assignRole('admin');
    }

    public function test_admin_can_access_hardware_catalog_resources_and_import_center(): void
    {
        $this->actingAs($this->admin)
            ->get(HardwareComponentResource::getUrl('index'))
            ->assertOk();

        $this->actingAs($this->admin)
            ->get(HardwareComponentResource::getUrl('create'))
            ->assertOk();

        $this->actingAs($this->admin)
            ->get(ManufacturerResource::getUrl('index'))
            ->assertOk();

        $this->actingAs($this->admin)
            ->get(DataSourceResource::getUrl('index'))
            ->assertOk();

        $this->actingAs($this->admin)
            ->get(HardwareImportCenter::getUrl())
            ->assertOk();
    }

    public function test_import_center_can_download_csv_template_for_t1_type(): void
    {
        $this->actingAs($this->admin);

        Livewire::test(HardwareImportCenter::class)
            ->callAction('template_cpu')
            ->assertFileDownloaded('hardware_template_cpu.csv');
    }

    public function test_hardware_component_bulk_verify_and_mark_needs_review_actions(): void
    {
        $this->actingAs($this->admin);

        $cpuType = ComponentType::query()->where('code', 'cpu')->firstOrFail();
        $manufacturer = Manufacturer::query()->firstOrFail();
        $source = DataSource::query()->firstOrFail();

        $component = HardwareComponent::query()->create([
            'type_id' => $cpuType->id,
            'manufacturer_id' => $manufacturer->id,
            'model' => 'Ryzen 5 7600',
            'display_name' => 'AMD Ryzen 5 7600',
            'slug' => 'amd-ryzen-5-7600',
            'data_status' => 'draft',
            'source_id' => $source->id,
        ]);

        Livewire::test(ListHardwareComponents::class)
            ->callTableBulkAction('verify', [$component])
            ->assertHasNoTableActionErrors();

        $this->assertSame('verified', $component->fresh()->data_status);
        $this->assertNotNull($component->fresh()->verified_at);

        Livewire::test(ListHardwareComponents::class)
            ->callTableBulkAction('mark_needs_review', [$component])
            ->assertHasNoTableActionErrors();

        $this->assertSame('needs_review', $component->fresh()->data_status);
    }
}
