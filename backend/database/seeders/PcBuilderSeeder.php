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

class PcBuilderSeeder extends Seeder
{
    public function run(): void
    {
        $pcComponents = Category::where('slug', 'pc-components')->first();
        if (! $pcComponents) {
            $pcComponents = Category::create([
                'uuid' => (string) Str::uuid(),
                'name_en' => 'PC Components',
                'name_ar' => 'قطع الحواسيب',
                'slug' => 'pc-components',
                'sort_order' => 1,
                'is_active' => true,
            ]);
        }

        // 1. Categories
        $mbCat = Category::firstOrCreate(['slug' => 'motherboards'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Motherboards',
            'name_ar' => 'اللوحات الأم',
            'sort_order' => 3,
            'is_active' => true,
        ]);

        $ramCat = Category::firstOrCreate(['slug' => 'memory-ram'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Memory (RAM)',
            'name_ar' => 'ذاكرة الرام',
            'sort_order' => 4,
            'is_active' => true,
        ]);

        $storageCat = Category::firstOrCreate(['slug' => 'storage'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Storage (SSD & HDD)',
            'name_ar' => 'وحدات التخزين',
            'sort_order' => 6,
            'is_active' => true,
        ]);

        $psuCat = Category::firstOrCreate(['slug' => 'power-supply-units'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'Power Supply Units (PSU)',
            'name_ar' => 'مزودات الطاقة',
            'sort_order' => 7,
            'is_active' => true,
        ]);

        $coolerCat = Category::firstOrCreate(['slug' => 'cpu-coolers'], [
            'uuid' => (string) Str::uuid(),
            'parent_id' => $pcComponents->id,
            'name_en' => 'CPU Coolers',
            'name_ar' => 'مبردات المعالج',
            'sort_order' => 8,
            'is_active' => true,
        ]);

        $cpuCat = Category::where('slug', 'processors-cpu')->first();
        $gpuCat = Category::where('slug', 'graphics-cards-gpu')->first();
        $caseCat = Category::where('slug', 'cases')->first();

        // 2. Brands
        $asus = Brand::firstOrCreate(['slug' => 'asus'], ['name' => 'ASUS ROG', 'uuid' => (string) Str::uuid()]);
        $intel = Brand::firstOrCreate(['slug' => 'intel'], ['name' => 'Intel', 'uuid' => (string) Str::uuid()]);
        $msi = Brand::firstOrCreate(['slug' => 'msi'], ['name' => 'MSI', 'uuid' => (string) Str::uuid()]);
        $corsair = Brand::firstOrCreate(['slug' => 'corsair'], ['name' => 'Corsair', 'uuid' => (string) Str::uuid()]);
        $samsung = Brand::firstOrCreate(['slug' => 'samsung'], ['name' => 'Samsung', 'uuid' => (string) Str::uuid()]);
        $nzxt = Brand::firstOrCreate(['slug' => 'nzxt'], ['name' => 'NZXT', 'uuid' => (string) Str::uuid()]);
        $deepcool = Brand::firstOrCreate(['slug' => 'deepcool'], ['name' => 'DeepCool', 'uuid' => (string) Str::uuid()]);
        $lianli = Brand::firstOrCreate(['slug' => 'lian-li'], ['name' => 'Lian Li', 'uuid' => (string) Str::uuid()]);

        // 3. Products
        // A. Motherboard 1: ASUS ROG Strix B650E-E
        $mb1 = Product::firstOrCreate(['sku' => 'MB-ASUS-B650E-E'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $mbCat->id,
            'brand_id' => $asus->id,
            'slug' => 'asus-rog-strix-b650e-e-gaming-wifi',
            'barcode' => '471108191234',
            'name_en' => 'ASUS ROG Strix B650E-E Gaming WiFi',
            'name_ar' => 'لوحة أم أسوس روج ستريكس B650E-E واي فاي',
            'description_en' => 'PCIe 5.0, 16+2 power stages, DDR5 memory support, dual PCIe 5.0 M.2 slots.',
            'description_ar' => 'دعم معمارية PCIe 5.0 ومراحل طاقة 16+2 وذواكر DDR5 ومنفذي M.2 فائقي السرعة.',
            'base_price_piastres' => 1550000,
            'sale_price_piastres' => 1420000,
            'is_active' => true,
            'is_featured' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $mb1->id], [
            'image_url' => 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $mb1->id, 'attribute_key' => 'socket'], ['attribute_value' => 'AM5']);
        ProductAttribute::firstOrCreate(['product_id' => $mb1->id, 'attribute_key' => 'ram_type'], ['attribute_value' => 'DDR5']);
        ProductAttribute::firstOrCreate(['product_id' => $mb1->id, 'attribute_key' => 'form_factor'], ['attribute_value' => 'ATX']);
        Inventory::firstOrCreate(['product_id' => $mb1->id], ['quantity_on_hand' => 20]);

        // B. Motherboard 2: MSI MAG Z790 Tomahawk
        $mb2 = Product::firstOrCreate(['sku' => 'MB-MSI-Z790-TOMAHAWK'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $mbCat->id,
            'brand_id' => $msi->id,
            'slug' => 'msi-mag-z790-tomahawk-wifi',
            'barcode' => '471907299123',
            'name_en' => 'MSI MAG Z790 Tomahawk WiFi',
            'name_ar' => 'لوحة أم إم إس آي ماج Z790 توماهوك واي فاي',
            'description_en' => 'Intel Z790 Chipset, LGA1700 Socket, DDR5 support, Lightning Gen 5 PCIe.',
            'description_ar' => 'شريحة إنتل Z790، سوكيت LGA1700، دعم ذواكر DDR5 وفتحة PCIe الجيل الخامس.',
            'base_price_piastres' => 1480000,
            'sale_price_piastres' => 1350000,
            'is_active' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $mb2->id], [
            'image_url' => 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $mb2->id, 'attribute_key' => 'socket'], ['attribute_value' => 'LGA1700']);
        ProductAttribute::firstOrCreate(['product_id' => $mb2->id, 'attribute_key' => 'ram_type'], ['attribute_value' => 'DDR5']);
        ProductAttribute::firstOrCreate(['product_id' => $mb2->id, 'attribute_key' => 'form_factor'], ['attribute_value' => 'ATX']);
        Inventory::firstOrCreate(['product_id' => $mb2->id], ['quantity_on_hand' => 18]);

        // C. RAM 1: Corsair Vengeance RGB DDR5 32GB
        $ram1 = Product::firstOrCreate(['sku' => 'RAM-CORSAIR-DDR5-32G'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $ramCat->id,
            'brand_id' => $corsair->id,
            'slug' => 'corsair-vengeance-rgb-32gb-ddr5-6000',
            'barcode' => '840006691234',
            'name_en' => 'Corsair Vengeance RGB 32GB (2x16GB) DDR5-6000 CL30',
            'name_ar' => 'رامات كورسير فينجينس آر جي بي 32 جيجا DDR5-6000',
            'description_en' => 'Optimized for AMD EXPO and Intel XMP with panoramic RGB light bar.',
            'description_ar' => 'متوافقة مع AMD EXPO وIntel XMP مع إضاءة بانورامية ساحرة.',
            'base_price_piastres' => 620000,
            'sale_price_piastres' => 580000,
            'is_active' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $ram1->id], [
            'image_url' => 'https://images.unsplash.com/photo-1562976540-1502c2145186?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $ram1->id, 'attribute_key' => 'ram_type'], ['attribute_value' => 'DDR5']);
        ProductAttribute::firstOrCreate(['product_id' => $ram1->id, 'attribute_key' => 'capacity_gb'], ['attribute_value' => '32']);
        ProductAttribute::firstOrCreate(['product_id' => $ram1->id, 'attribute_key' => 'speed_mhz'], ['attribute_value' => '6000']);
        Inventory::firstOrCreate(['product_id' => $ram1->id], ['quantity_on_hand' => 35]);

        // D. Storage 1: Samsung 990 PRO 2TB NVMe
        $ssd1 = Product::firstOrCreate(['sku' => 'SSD-SAMSUNG-990PRO-2TB'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $storageCat->id,
            'brand_id' => $samsung->id,
            'slug' => 'samsung-990-pro-2tb-pcie-4-nvme-ssd',
            'barcode' => '887276701234',
            'name_en' => 'Samsung 990 PRO 2TB PCIe 4.0 NVMe M.2 SSD',
            'name_ar' => 'سامسونج 990 برو 2 تيرا بايت M.2 NVMe الجيل الرابع',
            'description_en' => 'Sequential read speeds up to 7,450 MB/s with smart thermal control.',
            'description_ar' => 'سرعة قراءة تصل إلى 7450 ميجابايت/ثانية مع نظام تحكم حراري ذكي.',
            'base_price_piastres' => 1050000,
            'sale_price_piastres' => 980000,
            'is_active' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $ssd1->id], [
            'image_url' => 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $ssd1->id, 'attribute_key' => 'form_factor'], ['attribute_value' => 'M.2 2280']);
        ProductAttribute::firstOrCreate(['product_id' => $ssd1->id, 'attribute_key' => 'interface'], ['attribute_value' => 'PCIe 4.0 x4']);
        Inventory::firstOrCreate(['product_id' => $ssd1->id], ['quantity_on_hand' => 45]);

        // E. PSU 1: Corsair RM850x 850W Gold
        $psu1 = Product::firstOrCreate(['sku' => 'PSU-CORSAIR-RM850X'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $psuCat->id,
            'brand_id' => $corsair->id,
            'slug' => 'corsair-rm850x-850w-gold-fully-modular-psu',
            'barcode' => '840006631234',
            'name_en' => 'Corsair RM850x 850W 80+ Gold Fully Modular PSU',
            'name_ar' => 'مزود طاقة كورسير RM850x قدرة 850 واط ذهبي بالكامل',
            'description_en' => 'Zero RPM fan mode, 100% Japanese 105C capacitors, 80 PLUS Gold efficiency.',
            'description_ar' => 'مكثفات يابانية 100%، كفاءة طاقة 80 PLUS Gold وهدوء مطلق في الأحمال المنخفضة.',
            'base_price_piastres' => 820000,
            'sale_price_piastres' => 760000,
            'is_active' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $psu1->id], [
            'image_url' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $psu1->id, 'attribute_key' => 'wattage'], ['attribute_value' => '850', 'attribute_unit' => 'W']);
        ProductAttribute::firstOrCreate(['product_id' => $psu1->id, 'attribute_key' => 'efficiency_rating'], ['attribute_value' => '80+ Gold']);
        Inventory::firstOrCreate(['product_id' => $psu1->id], ['quantity_on_hand' => 30]);

        // F. CPU Cooler 1: NZXT Kraken Elite 360 RGB
        $cooler1 = Product::firstOrCreate(['sku' => 'CLR-NZXT-KRAKEN-360'], [
            'uuid' => (string) Str::uuid(),
            'category_id' => $coolerCat->id,
            'brand_id' => $nzxt->id,
            'slug' => 'nzxt-kraken-elite-360-rgb-liquid-cooler',
            'barcode' => '815671011234',
            'name_en' => 'NZXT Kraken Elite 360 RGB AIO Liquid Cooler',
            'name_ar' => 'مبرد مائي إن زد إكس تي كراكن إيليت 360 آر جي بي',
            'description_en' => '2.36 inch wide-angle LCD display with 60Hz refresh, high-performance Asetek pump.',
            'description_ar' => 'شاشة LCD عريضة لعرض درجات الحرارة وصور GIF ومضخة أستيك فائقة الأداء.',
            'base_price_piastres' => 1350000,
            'sale_price_piastres' => 1250000,
            'is_active' => true,
        ]);
        ProductImage::firstOrCreate(['product_id' => $cooler1->id], [
            'image_url' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
            'is_primary' => true,
        ]);
        ProductAttribute::firstOrCreate(['product_id' => $cooler1->id, 'attribute_key' => 'supported_sockets'], ['attribute_value' => 'AM5, AM4, LGA1700, LGA1200']);
        ProductAttribute::firstOrCreate(['product_id' => $cooler1->id, 'attribute_key' => 'radiator_size_mm'], ['attribute_value' => '360', 'attribute_unit' => 'mm']);
        Inventory::firstOrCreate(['product_id' => $cooler1->id], ['quantity_on_hand' => 22]);

        // G. Second GPU: MSI RTX 4070 Ti SUPER 16GB
        if ($gpuCat) {
            $gpu2 = Product::firstOrCreate(['sku' => 'GPU-MSI-4070TIS-16G'], [
                'uuid' => (string) Str::uuid(),
                'category_id' => $gpuCat->id,
                'brand_id' => $msi->id,
                'slug' => 'msi-geforce-rtx-4070-ti-super-16g-gaming-x-slim',
                'barcode' => '471907299555',
                'name_en' => 'MSI GeForce RTX 4070 Ti SUPER 16G Gaming X Slim',
                'name_ar' => 'كارت شاشة إم إس آي آر تي إكس 4070 تي آي سوبر 16 جيجا',
                'description_en' => 'Tri Frozr 3 thermal design with TORX Fan 5.0 and copper baseplate.',
                'description_ar' => 'تبريد تراي فروزر 3 المتطور بتصميم نحيف يناسب مختلف الصناديق.',
                'base_price_piastres' => 4800000,
                'sale_price_piastres' => 4500000,
                'is_active' => true,
            ]);
            ProductImage::firstOrCreate(['product_id' => $gpu2->id], [
                'image_url' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
                'is_primary' => true,
            ]);
            ProductAttribute::firstOrCreate(['product_id' => $gpu2->id, 'attribute_key' => 'chipset'], ['attribute_value' => 'RTX 4070 Ti SUPER']);
            ProductAttribute::firstOrCreate(['product_id' => $gpu2->id, 'attribute_key' => 'vram_gb'], ['attribute_value' => '16', 'attribute_unit' => 'GB']);
            ProductAttribute::firstOrCreate(['product_id' => $gpu2->id, 'attribute_key' => 'length_mm'], ['attribute_value' => '305', 'attribute_unit' => 'mm']);
            ProductAttribute::firstOrCreate(['product_id' => $gpu2->id, 'attribute_key' => 'tdp_watts'], ['attribute_value' => '285', 'attribute_unit' => 'W']);
            Inventory::firstOrCreate(['product_id' => $gpu2->id], ['quantity_on_hand' => 12]);
        }
    }
}
