<?php

namespace Database\Seeders;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Inventory;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductImage;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class CatalogSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Categories
        $pcComponents = Category::firstOrCreate(['slug' => 'pc-components'], [
            'uuid' => (string) Str::uuid(),
            'name_en' => 'PC Components',
            'name_ar' => 'قطع الحواسيب',
            'sort_order' => 1,
            'is_active' => true,
        ]);

        $cpuCategory = Category::firstOrCreate(['slug' => 'processors-cpu'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Processors (CPU)',
            'name_ar' => 'المعالجات المركزية',
            'sort_order' => 1,
            'is_active' => true,
        ]);

        $gpuCategory = Category::firstOrCreate(['slug' => 'graphics-cards-gpu'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Graphics Cards (GPU)',
            'name_ar' => 'كروت الشاشة',
            'sort_order' => 2,
            'is_active' => true,
        ]);

        $mbCategory = Category::firstOrCreate(['slug' => 'motherboards'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Motherboards',
            'name_ar' => 'اللوحات الأم',
            'sort_order' => 3,
            'is_active' => true,
        ]);

        $ramCategory = Category::firstOrCreate(['slug' => 'memory-ram'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Memory (RAM)',
            'name_ar' => 'ذاكرة الرام',
            'sort_order' => 4,
            'is_active' => true,
        ]);

        $caseCategory = Category::firstOrCreate(['slug' => 'cases'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'PC Cases',
            'name_ar' => 'صناديق الحواسيب',
            'sort_order' => 5,
            'is_active' => true,
        ]);

        $caveGearCategory = Category::firstOrCreate(['slug' => 'cave-x-gear'], [
            'uuid' => (string) Str::uuid(),
            'name_en' => 'Cave X Originals Gear',
            'name_ar' => 'منتجات كيف إكس الأصلية',
            'sort_order' => 6,
            'is_active' => true,
        ]);

        // 2. Brands
        $asus = Brand::firstOrCreate(['slug' => 'asus'], ['name' => 'ASUS ROG', 'uuid' => (string) Str::uuid()]);
        $amd = Brand::firstOrCreate(['slug' => 'amd'], ['name' => 'AMD', 'uuid' => (string) Str::uuid()]);
        $corsair = Brand::firstOrCreate(['slug' => 'corsair'], ['name' => 'Corsair', 'uuid' => (string) Str::uuid()]);
        $cavex = Brand::firstOrCreate(['slug' => 'cave-x-originals'], ['name' => 'Cave X Originals', 'uuid' => (string) Str::uuid()]);

        // 3. Products
        // Product 1: RTX 4080 Super (Flash Deal)
        $gpu = Product::firstOrCreate(['sku' => 'GPU-ASUS-4080S-16G'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $gpuCategory->id,
            'brand_id' => $asus->id,
            'slug' => 'asus-rog-strix-geforce-rtx-4080-super-16gb',
            'barcode' => '471138743128',
            'name_en' => 'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC',
            'name_ar' => 'كارت شاشة أسوس روج ستريكس آر تي إكس 4080 سوبر 16 جيجا',
            'description_en' => 'Extreme cooling, axial-tech triple fans, dual BIOS, and Ada Lovelace architecture.',
            'description_ar' => 'معمارية آدا لوفليس المتطورة مع نظام تبريد محوري ثلاثي فائق الهدوء وبايوس مزدوج.',
            'base_price_piastres' => 5600000,
            'sale_price_piastres' => 4999900,
            'is_active' => true,
            'is_featured' => true,
            'is_cave_original' => false,
        ]);

        ProductImage::firstOrCreate(['product_id' => $gpu->id, 'image_url' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80'], [
            'is_primary' => true,
            'sort_order' => 1,
        ]);

        ProductAttribute::firstOrCreate(['product_id' => $gpu->id, 'attribute_key' => 'chipset'], [
            'attribute_value' => 'RTX 4080 SUPER',
            'is_filterable' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $gpu->id, 'attribute_key' => 'vram_gb'], [
            'attribute_value' => '16',
            'attribute_unit' => 'GB',
            'is_filterable' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $gpu->id, 'attribute_key' => 'length_mm'], [
            'attribute_value' => '357',
            'attribute_unit' => 'mm',
            'is_filterable' => true,
        ]);

        Inventory::firstOrCreate(['product_id' => $gpu->id], [
            'quantity_on_hand' => 15,
            'quantity_reserved' => 1,
            'safety_stock_threshold' => 3,
        ]);

        // Product 2: AMD Ryzen 7 7800X3D
        $cpu = Product::firstOrCreate(['sku' => 'CPU-AMD-7800X3D'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $cpuCategory->id,
            'brand_id' => $amd->id,
            'slug' => 'amd-ryzen-7-7800x3d-processor',
            'barcode' => '730143314930',
            'name_en' => 'AMD Ryzen 7 7800X3D Gaming Processor',
            'name_ar' => 'معالج أيه إم دي رايزن 7 7800X3D للألعاب',
            'description_en' => '8 Cores, 16 Threads with AMD 3D V-Cache Technology, AM5 Socket.',
            'description_ar' => 'معالج الألعاب الأقوى بتقنية 3D V-Cache، 8 أنوية و16 مسار لسوكيت AM5.',
            'base_price_piastres' => 2250000,
            'sale_price_piastres' => 2099900,
            'is_active' => true,
            'is_featured' => true,
            'is_cave_original' => false,
        ]);

        ProductImage::firstOrCreate(['product_id' => $cpu->id, 'image_url' => 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80'], [
            'is_primary' => true,
            'sort_order' => 1,
        ]);

        ProductAttribute::firstOrCreate(['product_id' => $cpu->id, 'attribute_key' => 'socket'], [
            'attribute_value' => 'AM5',
            'is_filterable' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $cpu->id, 'attribute_key' => 'tdp_watts'], [
            'attribute_value' => '120',
            'attribute_unit' => 'W',
            'is_filterable' => true,
        ]);

        Inventory::firstOrCreate(['product_id' => $cpu->id], [
            'quantity_on_hand' => 40,
            'quantity_reserved' => 0,
            'safety_stock_threshold' => 5,
        ]);

        // Product 3: Cave X Sentinel V2 Case
        $case = Product::firstOrCreate(['sku' => 'CASE-CVX-SENTINEL'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $caseCategory->id,
            'brand_id' => $cavex->id,
            'slug' => 'cave-x-sentinel-v2-mid-tower-chassis',
            'barcode' => '622123456789',
            'name_en' => 'Cave X Sentinel V2 Cyber-Chassis Mid-Tower',
            'name_ar' => 'كيسة حاسوب كيف إكس سنتينل V2 سايبر ميد تاور',
            'description_en' => 'Ultra-airflow front mesh with integrated ARGB matrix, supports up to 420mm GPUs.',
            'description_ar' => 'واجهة شبكية فائقة التهوية مع شاشة ماتريكس ودعم كامل لكروت الشاشة حتى 420 مم.',
            'base_price_piastres' => 520000,
            'sale_price_piastres' => 460000,
            'is_active' => true,
            'is_featured' => true,
            'is_cave_original' => true,
        ]);

        ProductImage::firstOrCreate(['product_id' => $case->id, 'image_url' => 'https://images.unsplash.com/photo-1587202372616-b43abea06c2a?auto=format&fit=crop&w=800&q=80'], [
            'is_primary' => true,
            'sort_order' => 1,
        ]);

        ProductAttribute::firstOrCreate(['product_id' => $case->id, 'attribute_key' => 'max_gpu_length_mm'], [
            'attribute_value' => '420',
            'attribute_unit' => 'mm',
            'is_filterable' => true,
        ]);

        Inventory::firstOrCreate(['product_id' => $case->id], [
            'quantity_on_hand' => 25,
            'quantity_reserved' => 0,
            'safety_stock_threshold' => 4,
        ]);
    }
}
