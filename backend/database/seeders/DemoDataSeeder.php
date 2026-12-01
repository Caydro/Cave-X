<?php

namespace Database\Seeders;

use App\Enums\Nexus\DealStatus;
use App\Enums\Nexus\ListingCategory;
use App\Enums\Nexus\ListingCondition;
use App\Enums\Nexus\ListingStatus;
use App\Enums\Nexus\MeetupStatus;
use App\Enums\Nexus\OfferStatus;
use App\Models\Address;
use App\Models\Brand;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Category;
use App\Models\Inventory;
use App\Models\NexusConversation;
use App\Models\NexusDeal;
use App\Models\NexusListing;
use App\Models\NexusListingBookmark;
use App\Models\NexusMeetup;
use App\Models\NexusMessage;
use App\Models\NexusOffer;
use App\Models\NexusReview;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\OrderStatusHistory;
use App\Models\Payment;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductImage;
use App\Models\SafeMeetupSpot;
use App\Models\SavedBuild;
use App\Models\SavedBuildItem;
use App\Models\User;
use App\Models\Wishlist;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(RolesAndPermissionsSeeder::class);

        $users = $this->seedUsers();
        $categories = $this->seedCategories();
        $brands = $this->seedBrands();
        $products = $this->seedProducts($categories, $brands);

        $customer = $users['customer'];
        $peers = $users['peers'];

        $addresses = $this->seedAddresses($customer, $peers);
        $this->seedCartAndWishlist($customer, $products);
        $this->seedOrders($customer, $peers, $addresses, $products);
        $this->seedSavedBuilds($customer, $peers, $products);
        $this->seedNotifications($customer, $peers);

        $listings = $this->seedNexusListings($customer, $peers);
        $this->seedNexusActivity($customer, $peers, $listings);
    }

    /**
     * @return array{admin: User, staff: User, customer: User, peers: array<int, User>}
     */
    private function seedUsers(): array
    {
        $admin = $this->upsertUser('admin@cavex.store', 'Cave X Super Admin', '+201000000001', 'admin');
        $staff = $this->upsertUser('staff@cavex.store', 'Ahmed Cave Staff', '+201000000002', 'staff');
        $customer = $this->upsertUser('customer@cavex.store', 'Omar Hassan Customer', '+201012345678', 'customer');
        $this->upsertUser('customer@cavex.local', 'Cave X Customer', '+201099999999', 'customer');

        $peerSpecs = [
            ['karim@cavex.store', 'Karim El-Masry', '+201020000001'],
            ['nadia@cavex.store', 'Nadia Mansour', '+201020000002'],
            ['youssef@cavex.store', 'Youssef Adel', '+201020000003'],
            ['salma@cavex.store', 'Salma Tarek', '+201020000004'],
            ['tarek@cavex.store', 'Tarek Nabil', '+201020000005'],
            ['mariam@cavex.store', 'Mariam Sherif', '+201020000006'],
            ['hassan@cavex.store', 'Hassan Khaled', '+201020000007'],
            ['farah@cavex.store', 'Farah Mostafa', '+201020000008'],
        ];

        $peers = [];
        foreach ($peerSpecs as [$email, $name, $phone]) {
            $peers[] = $this->upsertUser($email, $name, $phone, 'customer');
        }

        return [
            'admin' => $admin,
            'staff' => $staff,
            'customer' => $customer,
            'peers' => $peers,
        ];
    }

    private function upsertUser(string $email, string $name, string $phone, string $role): User
    {
        $user = User::firstOrCreate(['email' => $email], [
            'name' => $name,
            'phone' => $phone,
            'password' => Hash::make('password'),
            'status' => 'active',
            'email_verified_at' => now(),
            'phone_verified_at' => now(),
        ]);

        if (! $user->hasRole($role)) {
            $user->assignRole($role);
        }

        return $user;
    }

    /**
     * @return array<string, Category>
     */
    private function seedCategories(): array
    {
        $pcComponents = Category::firstOrCreate(['slug' => 'pc-components'], [
            'uuid' => (string) Str::uuid(),
            'name_en' => 'PC Components',
            'name_ar' => 'قطع الحواسيب',
            'sort_order' => 1,
            'is_active' => true,
        ]);

        $defs = [
            'processors-cpu' => ['Processors (CPU)', 'المعالجات المركزية', $pcComponents->id, 1],
            'graphics-cards-gpu' => ['Graphics Cards (GPU)', 'كروت الشاشة', $pcComponents->id, 2],
            'motherboards' => ['Motherboards', 'اللوحات الأم', $pcComponents->id, 3],
            'memory-ram' => ['Memory (RAM)', 'ذاكرة الرام', $pcComponents->id, 4],
            'cases' => ['PC Cases', 'صناديق الحواسيب', $pcComponents->id, 5],
            'storage' => ['Storage (SSD & HDD)', 'وحدات التخزين', $pcComponents->id, 6],
            'power-supply-units' => ['Power Supply Units (PSU)', 'مزودات الطاقة', $pcComponents->id, 7],
            'cpu-coolers' => ['CPU Coolers', 'مبردات المعالج', $pcComponents->id, 8],
            'monitors' => ['Gaming Monitors', 'شاشات الألعاب', null, 9],
            'peripherals' => ['Peripherals & Gear', 'ملحقات الألعاب', null, 10],
            'cave-x-gear' => ['Cave X Originals Gear', 'منتجات كيف إكس الأصلية', null, 11],
        ];

        $categories = ['pc-components' => $pcComponents];
        foreach ($defs as $slug => [$en, $ar, $parentId, $sort]) {
            $categories[$slug] = Category::firstOrCreate(['slug' => $slug], [
                'uuid' => (string) Str::uuid(),
                'parent_id' => $parentId,
                'name_en' => $en,
                'name_ar' => $ar,
                'sort_order' => $sort,
                'is_active' => true,
            ]);
        }

        return $categories;
    }

    /**
     * @return array<string, Brand>
     */
    private function seedBrands(): array
    {
        $defs = [
            'asus' => 'ASUS ROG',
            'amd' => 'AMD',
            'intel' => 'Intel',
            'nvidia' => 'NVIDIA',
            'msi' => 'MSI',
            'gigabyte' => 'Gigabyte',
            'corsair' => 'Corsair',
            'gskill' => 'G.Skill',
            'kingston' => 'Kingston',
            'samsung' => 'Samsung',
            'wd' => 'Western Digital',
            'crucial' => 'Crucial',
            'seasonic' => 'Seasonic',
            'nzxt' => 'NZXT',
            'lian-li' => 'Lian Li',
            'deepcool' => 'DeepCool',
            'noctua' => 'Noctua',
            'lg' => 'LG',
            'logitech' => 'Logitech',
            'razer' => 'Razer',
            'keychron' => 'Keychron',
            'cave-x-originals' => 'Cave X Originals',
        ];

        $brands = [];
        foreach ($defs as $slug => $name) {
            $brands[$slug] = Brand::firstOrCreate(['slug' => $slug], [
                'uuid' => (string) Str::uuid(),
                'name' => $name,
            ]);
        }

        return $brands;
    }

    /**
     * Seed 65+ store products including 55+ PC Builder compatible components.
     *
     * @param  array<string, Category>  $categories
     * @param  array<string, Brand>  $brands
     * @return array<string, Product>
     */
    private function seedProducts(array $categories, array $brands): array
    {
        $images = [
            'processors-cpu' => 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80',
            'graphics-cards-gpu' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
            'motherboards' => 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80',
            'memory-ram' => 'https://images.unsplash.com/photo-1562976540-1502c2145186?auto=format&fit=crop&w=800&q=80',
            'storage' => 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=80',
            'power-supply-units' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
            'cases' => 'https://images.unsplash.com/photo-1587202372616-b43abea06c2a?auto=format&fit=crop&w=800&q=80',
            'cpu-coolers' => 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',
            'monitors' => 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&w=800&q=80',
            'peripherals' => 'https://images.unsplash.com/photo-1527814050087-3793815479db?auto=format&fit=crop&w=800&q=80',
        ];

        // Each item: [sku, category, brand, name_en, name_ar, base_piastres, sale_piastres, featured, cave_original, stock, attrs]
        $specs = [
            // CPUs (8)
            ['CPU-AMD-7800X3D', 'processors-cpu', 'amd', 'AMD Ryzen 7 7800X3D Gaming Processor', 'معالج أيه إم دي رايزن 7 7800X3D للألعاب', 2250000, 2099900, true, false, 40, ['socket' => ['AM5', null], 'tdp_watts' => ['120', 'W']]],
            ['CPU-AMD-7950X3D', 'processors-cpu', 'amd', 'AMD Ryzen 9 7950X3D 16-Core Processor', 'معالج رايزن 9 7950X3D 16 نواة', 3450000, 3290000, true, false, 15, ['socket' => ['AM5', null], 'tdp_watts' => ['120', 'W']]],
            ['CPU-AMD-7600X', 'processors-cpu', 'amd', 'AMD Ryzen 5 7600X 6-Core Processor', 'معالج رايزن 5 7600X 6 أنوية', 1290000, 1180000, false, false, 35, ['socket' => ['AM5', null], 'tdp_watts' => ['105', 'W']]],
            ['CPU-AMD-5700X3D', 'processors-cpu', 'amd', 'AMD Ryzen 7 5700X3D AM4 Processor', 'معالج رايزن 7 5700X3D سوكيت AM4', 1150000, 1080000, false, false, 28, ['socket' => ['AM4', null], 'tdp_watts' => ['105', 'W']]],
            ['CPU-INTEL-14900K', 'processors-cpu', 'intel', 'Intel Core i9-14900K 24-Core Processor', 'معالج إنتل كور i9-14900K', 3150000, 2980000, true, false, 18, ['socket' => ['LGA1700', null], 'tdp_watts' => ['125', 'W']]],
            ['CPU-INTEL-14700K', 'processors-cpu', 'intel', 'Intel Core i7-14700K 20-Core Processor', 'معالج إنتل كور i7-14700K', 2290000, 2150000, false, false, 25, ['socket' => ['LGA1700', null], 'tdp_watts' => ['125', 'W']]],
            ['CPU-INTEL-14600K', 'processors-cpu', 'intel', 'Intel Core i5-14600K 14-Core Processor', 'معالج إنتل كور i5-14600K', 1650000, 1540000, false, false, 32, ['socket' => ['LGA1700', null], 'tdp_watts' => ['125', 'W']]],
            ['CPU-INTEL-13400F', 'processors-cpu', 'intel', 'Intel Core i5-13400F 10-Core Processor', 'معالج إنتل كور i5-13400F', 980000, 920000, false, false, 45, ['socket' => ['LGA1700', null], 'tdp_watts' => ['65', 'W']]],

            // GPUs (8)
            ['GPU-ASUS-4080S-16G', 'graphics-cards-gpu', 'asus', 'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC', 'كارت شاشة أسوس روج ستريكس RTX 4080 سوبر', 5600000, 4999900, true, false, 15, ['chipset' => ['RTX 4080 SUPER', null], 'vram_gb' => ['16', 'GB'], 'length_mm' => ['357', 'mm'], 'tdp_watts' => ['320', 'W']]],
            ['GPU-MSI-4070TIS-16G', 'graphics-cards-gpu', 'msi', 'MSI GeForce RTX 4070 Ti SUPER 16G Gaming X Slim', 'كارت شاشة إم إس آي RTX 4070 Ti سوبر', 4800000, 4500000, true, false, 12, ['chipset' => ['RTX 4070 Ti SUPER', null], 'vram_gb' => ['16', 'GB'], 'length_mm' => ['305', 'mm'], 'tdp_watts' => ['285', 'W']]],
            ['GPU-ASUS-4090-24G', 'graphics-cards-gpu', 'asus', 'ASUS TUF Gaming GeForce RTX 4090 24GB OC', 'كارت شاشة أسوس TUF RTX 4090 24 جيجا', 9800000, 9450000, true, false, 6, ['chipset' => ['RTX 4090', null], 'vram_gb' => ['24', 'GB'], 'length_mm' => ['348', 'mm'], 'tdp_watts' => ['450', 'W']]],
            ['GPU-GIGA-4070S-12G', 'graphics-cards-gpu', 'gigabyte', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 'كارت شاشة جيجابايت RTX 4070 سوبر 12 جيجا', 3450000, 3290000, false, false, 20, ['chipset' => ['RTX 4070 SUPER', null], 'vram_gb' => ['12', 'GB'], 'length_mm' => ['261', 'mm'], 'tdp_watts' => ['220', 'W']]],
            ['GPU-MSI-4060TI-8G', 'graphics-cards-gpu', 'msi', 'MSI GeForce RTX 4060 Ti Ventus 2X Black 8GB', 'كارت شاشة إم إس آي RTX 4060 Ti 8 جيجا', 2190000, 2050000, false, false, 28, ['chipset' => ['RTX 4060 Ti', null], 'vram_gb' => ['8', 'GB'], 'length_mm' => ['199', 'mm'], 'tdp_watts' => ['160', 'W']]],
            ['GPU-GIGA-4060-8G', 'graphics-cards-gpu', 'gigabyte', 'Gigabyte GeForce RTX 4060 Eagle OC 8GB', 'كارت شاشة جيجابايت RTX 4060 إيجل 8 جيجا', 1690000, 1590000, false, false, 35, ['chipset' => ['RTX 4060', null], 'vram_gb' => ['8', 'GB'], 'length_mm' => ['272', 'mm'], 'tdp_watts' => ['115', 'W']]],
            ['GPU-AMD-7900XTX-24G', 'graphics-cards-gpu', 'amd', 'AMD Radeon RX 7900 XTX 24GB Reference', 'كارت شاشة راديون RX 7900 XTX 24 جيجا', 5150000, 4890000, false, false, 10, ['chipset' => ['RX 7900 XTX', null], 'vram_gb' => ['24', 'GB'], 'length_mm' => ['287', 'mm'], 'tdp_watts' => ['355', 'W']]],
            ['GPU-GIGA-7800XT-16G', 'graphics-cards-gpu', 'gigabyte', 'Gigabyte Radeon RX 7800 XT Gaming OC 16GB', 'كارت شاشة جيجابايت RX 7800 XT 16 جيجا', 2790000, 2650000, false, false, 18, ['chipset' => ['RX 7800 XT', null], 'vram_gb' => ['16', 'GB'], 'length_mm' => ['302', 'mm'], 'tdp_watts' => ['263', 'W']]],

            // Motherboards (7)
            ['MB-ASUS-B650E-E', 'motherboards', 'asus', 'ASUS ROG Strix B650E-E Gaming WiFi', 'لوحة أم أسوس روج ستريكس B650E-E واي فاي', 1550000, 1420000, true, false, 20, ['socket' => ['AM5', null], 'ram_type' => ['DDR5', null], 'form_factor' => ['ATX', null]]],
            ['MB-MSI-Z790-TOMAHAWK', 'motherboards', 'msi', 'MSI MAG Z790 Tomahawk WiFi', 'لوحة أم إم إس آي ماج Z790 توماهوك', 1480000, 1350000, false, false, 18, ['socket' => ['LGA1700', null], 'ram_type' => ['DDR5', null], 'form_factor' => ['ATX', null]]],
            ['MB-GIGA-B650-AORUS', 'motherboards', 'gigabyte', 'Gigabyte B650 AORUS Elite AX', 'لوحة أم جيجابايت B650 أوروس إيليت', 1190000, 1120000, false, false, 24, ['socket' => ['AM5', null], 'ram_type' => ['DDR5', null], 'form_factor' => ['ATX', null]]],
            ['MB-MSI-B650M-MORTAR', 'motherboards', 'msi', 'MSI MAG B650M Mortar WiFi mATX', 'لوحة أم إم إس آي B650M مورتار', 1080000, 995000, false, false, 22, ['socket' => ['AM5', null], 'ram_type' => ['DDR5', null], 'form_factor' => ['mATX', null]]],
            ['MB-ASUS-Z790-HERO', 'motherboards', 'asus', 'ASUS ROG Maximus Z790 Hero', 'لوحة أم أسوس روج ماكسيموس Z790 هيرو', 3100000, 2950000, true, false, 8, ['socket' => ['LGA1700', null], 'ram_type' => ['DDR5', null], 'form_factor' => ['ATX', null]]],
            ['MB-GIGA-B760M-DS3H', 'motherboards', 'gigabyte', 'Gigabyte B760M DS3H DDR4 mATX', 'لوحة أم جيجابايت B760M DDR4', 690000, 640000, false, false, 30, ['socket' => ['LGA1700', null], 'ram_type' => ['DDR4', null], 'form_factor' => ['mATX', null]]],
            ['MB-ASUS-B550F-STRIX', 'motherboards', 'asus', 'ASUS ROG Strix B550-F Gaming WiFi II', 'لوحة أم أسوس روج ستريكس B550-F', 890000, 825000, false, false, 25, ['socket' => ['AM4', null], 'ram_type' => ['DDR4', null], 'form_factor' => ['ATX', null]]],

            // RAM (7)
            ['RAM-CORSAIR-DDR5-32G', 'memory-ram', 'corsair', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5-6000 CL30', 'رامات كورسير فينجينس 32 جيجا DDR5-6000', 620000, 580000, true, false, 35, ['ram_type' => ['DDR5', null], 'capacity_gb' => ['32', 'GB'], 'speed_mhz' => ['6000', 'MHz']]],
            ['RAM-GSKILL-Z5-32G', 'memory-ram', 'gskill', 'G.Skill Trident Z5 Neo RGB 32GB DDR5-6000 CL30', 'رامات جي سكيل ترايدنت Z5 نيو 32 جيجا', 660000, 625000, false, false, 28, ['ram_type' => ['DDR5', null], 'capacity_gb' => ['32', 'GB'], 'speed_mhz' => ['6000', 'MHz']]],
            ['RAM-GSKILL-Z5-64G', 'memory-ram', 'gskill', 'G.Skill Trident Z5 RGB 64GB (2x32GB) DDR5-6400', 'رامات جي سكيل 64 جيجا DDR5-6400', 1250000, 1190000, false, false, 14, ['ram_type' => ['DDR5', null], 'capacity_gb' => ['64', 'GB'], 'speed_mhz' => ['6400', 'MHz']]],
            ['RAM-KINGSTON-FURY-32G', 'memory-ram', 'kingston', 'Kingston Fury Beast 32GB (2x16GB) DDR5-5600', 'رامات كينجستون فيوري بيست 32 جيجا DDR5', 540000, 510000, false, false, 40, ['ram_type' => ['DDR5', null], 'capacity_gb' => ['32', 'GB'], 'speed_mhz' => ['5600', 'MHz']]],
            ['RAM-CORSAIR-DOM-64G', 'memory-ram', 'corsair', 'Corsair Dominator Titanium 64GB DDR5-6000', 'رامات كورسير دومينيتور تيتانيوم 64 جيجا', 1420000, 1350000, true, false, 10, ['ram_type' => ['DDR5', null], 'capacity_gb' => ['64', 'GB'], 'speed_mhz' => ['6000', 'MHz']]],
            ['RAM-CORSAIR-DDR4-32G', 'memory-ram', 'corsair', 'Corsair Vengeance LPX 32GB (2x16GB) DDR4-3600', 'رامات كورسير فينجينس 32 جيجا DDR4-3600', 390000, 365000, false, false, 42, ['ram_type' => ['DDR4', null], 'capacity_gb' => ['32', 'GB'], 'speed_mhz' => ['3600', 'MHz']]],
            ['RAM-KINGSTON-DDR4-16G', 'memory-ram', 'kingston', 'Kingston Fury Beast 16GB (2x8GB) DDR4-3200', 'رامات كينجستون فيوري 16 جيجا DDR4-3200', 220000, 199000, false, false, 50, ['ram_type' => ['DDR4', null], 'capacity_gb' => ['16', 'GB'], 'speed_mhz' => ['3200', 'MHz']]],

            // Storage (7)
            ['SSD-SAMSUNG-990PRO-2TB', 'storage', 'samsung', 'Samsung 990 PRO 2TB PCIe 4.0 NVMe M.2 SSD', 'سامسونج 990 برو 2 تيرا بايت NVMe', 1050000, 980000, true, false, 45, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 4.0 x4', null], 'capacity_gb' => ['2000', 'GB']]],
            ['SSD-SAMSUNG-990PRO-1TB', 'storage', 'samsung', 'Samsung 990 PRO 1TB PCIe 4.0 NVMe M.2 SSD', 'سامسونج 990 برو 1 تيرا بايت NVMe', 590000, 550000, false, false, 50, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 4.0 x4', null], 'capacity_gb' => ['1000', 'GB']]],
            ['SSD-WD-SN850X-2TB', 'storage', 'wd', 'WD Black SN850X 2TB NVMe Gen4 SSD', 'ويسترن ديجيتال بلاك SN850X 2 تيرا بايت', 960000, 895000, false, false, 30, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 4.0 x4', null], 'capacity_gb' => ['2000', 'GB']]],
            ['SSD-WD-SN770-1TB', 'storage', 'wd', 'WD Black SN770 1TB PCIe 4.0 NVMe SSD', 'ويسترن ديجيتال SN770 1 تيرا بايت', 440000, 415000, false, false, 40, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 4.0 x4', null], 'capacity_gb' => ['1000', 'GB']]],
            ['SSD-CRUCIAL-T700-2TB', 'storage', 'crucial', 'Crucial T700 2TB PCIe Gen5 NVMe M.2 SSD', 'كروشال T700 2 تيرا بايت الجيل الخامس', 1490000, 1390000, false, false, 12, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 5.0 x4', null], 'capacity_gb' => ['2000', 'GB']]],
            ['SSD-KINGSTON-NV2-1TB', 'storage', 'kingston', 'Kingston NV2 1TB M.2 2280 NVMe SSD', 'كينجستون NV2 1 تيرا بايت NVMe', 340000, 319000, false, false, 60, ['form_factor' => ['M.2 2280', null], 'interface' => ['PCIe 4.0 x4', null], 'capacity_gb' => ['1000', 'GB']]],
            ['SSD-SAMSUNG-870EVO-1TB', 'storage', 'samsung', 'Samsung 870 EVO 1TB 2.5-inch SATA III SSD', 'سامسونج 870 إيفو 1 تيرا بايت SATA', 460000, 430000, false, false, 35, ['form_factor' => ['2.5"', null], 'interface' => ['SATA III', null], 'capacity_gb' => ['1000', 'GB']]],

            // PSUs (6)
            ['PSU-CORSAIR-RM850X', 'power-supply-units', 'corsair', 'Corsair RM850x 850W 80+ Gold Fully Modular PSU', 'مزود طاقة كورسير RM850x 850 واط ذهبي', 820000, 760000, true, false, 30, ['wattage' => ['850', 'W'], 'efficiency_rating' => ['80+ Gold', null]]],
            ['PSU-CORSAIR-RM1000X', 'power-supply-units', 'corsair', 'Corsair RM1000x Shift 1000W 80+ Gold ATX 3.0', 'مزود طاقة كورسير RM1000x 1000 واط', 1120000, 1050000, false, false, 18, ['wattage' => ['1000', 'W'], 'efficiency_rating' => ['80+ Gold', null]]],
            ['PSU-SEASONIC-GX850', 'power-supply-units', 'seasonic', 'Seasonic Focus GX-850 ATX 3.0 850W 80+ Gold', 'مزود طاقة سيسونيك GX-850 850 واط', 890000, 840000, false, false, 20, ['wattage' => ['850', 'W'], 'efficiency_rating' => ['80+ Gold', null]]],
            ['PSU-SEASONIC-PX1000', 'power-supply-units', 'seasonic', 'Seasonic Vertex PX-1000 1000W 80+ Platinum', 'مزود طاقة سيسونيك 1000 واط بلاتينيوم', 1350000, 1280000, false, false, 10, ['wattage' => ['1000', 'W'], 'efficiency_rating' => ['80+ Platinum', null]]],
            ['PSU-MSI-A750GL', 'power-supply-units', 'msi', 'MSI MAG A750GL PCIE5 750W 80+ Gold', 'مزود طاقة إم إس آي A750GL 750 واط', 640000, 595000, false, false, 25, ['wattage' => ['750', 'W'], 'efficiency_rating' => ['80+ Gold', null]]],
            ['PSU-DEEPCOOL-PK650D', 'power-supply-units', 'deepcool', 'DeepCool PK650D 650W 80+ Bronze PSU', 'مزود طاقة ديب كول 650 واط برونزي', 350000, 325000, false, false, 40, ['wattage' => ['650', 'W'], 'efficiency_rating' => ['80+ Bronze', null]]],

            // Cases (6)
            ['CASE-CVX-SENTINEL', 'cases', 'cave-x-originals', 'Cave X Sentinel V2 Cyber-Chassis Mid-Tower', 'كيسة كيف إكس سنتينل V2 سايبر ميد تاور', 520000, 460000, true, true, 25, ['max_gpu_length_mm' => ['420', 'mm'], 'form_factor' => ['ATX', null]]],
            ['CASE-LIANLI-O11D-EVO', 'cases', 'lian-li', 'Lian Li O11 Dynamic EVO RGB Mid-Tower Case', 'كيسة ليان لي O11 ديناميك إيفو RGB', 980000, 920000, true, false, 16, ['max_gpu_length_mm' => ['455', 'mm'], 'form_factor' => ['ATX', null]]],
            ['CASE-LIANLI-LANCOOL-216', 'cases', 'lian-li', 'Lian Li Lancool 216 Airflow Mid-Tower', 'كيسة ليان لي لانكول 216', 590000, 545000, false, false, 22, ['max_gpu_length_mm' => ['392', 'mm'], 'form_factor' => ['ATX', null]]],
            ['CASE-NZXT-H9-FLOW', 'cases', 'nzxt', 'NZXT H9 Flow Dual-Chamber Mid-Tower', 'كيسة إن زد إكس تي H9 فلو', 920000, 865000, false, false, 14, ['max_gpu_length_mm' => ['435', 'mm'], 'form_factor' => ['ATX', null]]],
            ['CASE-CORSAIR-4000D', 'cases', 'corsair', 'Corsair 4000D Airflow Tempered Glass Mid-Tower', 'كيسة كورسير 4000D إيرفلو', 540000, 495000, false, false, 30, ['max_gpu_length_mm' => ['360', 'mm'], 'form_factor' => ['ATX', null]]],
            ['CASE-DEEPCOOL-CH370', 'cases', 'deepcool', 'DeepCool CH370 Micro-ATX Minimalist Case', 'كيسة ديب كول CH370 مايكرو ATX', 380000, 350000, false, false, 28, ['max_gpu_length_mm' => ['320', 'mm'], 'form_factor' => ['mATX', null]]],

            // CPU Coolers (6)
            ['CLR-NZXT-KRAKEN-360', 'cpu-coolers', 'nzxt', 'NZXT Kraken Elite 360 RGB AIO Liquid Cooler', 'مبرد مائي إن زد إكس تي كراكن إيليت 360', 1350000, 1250000, true, false, 22, ['supported_sockets' => ['AM5, AM4, LGA1700, LGA1200', null], 'radiator_size_mm' => ['360', 'mm']]],
            ['CLR-CORSAIR-H150I', 'cpu-coolers', 'corsair', 'Corsair iCUE H150i Elite LCD XT 360mm AIO', 'مبرد مائي كورسير H150i إيليت 360 مم', 1420000, 1340000, false, false, 15, ['supported_sockets' => ['AM5, AM4, LGA1700', null], 'radiator_size_mm' => ['360', 'mm']]],
            ['CLR-DEEPCOOL-LS720', 'cpu-coolers', 'deepcool', 'DeepCool LS720 360mm ARGB Liquid Cooler', 'مبرد مائي ديب كول LS720 360 مم', 680000, 625000, false, false, 24, ['supported_sockets' => ['AM5, AM4, LGA1700', null], 'radiator_size_mm' => ['360', 'mm']]],
            ['CLR-DEEPCOOL-AK620', 'cpu-coolers', 'deepcool', 'DeepCool AK620 Zero Dark Dual-Tower Air Cooler', 'مبرد هوائي ديب كول AK620 زيرو دارك', 390000, 355000, false, false, 35, ['supported_sockets' => ['AM5, AM4, LGA1700', null], 'radiator_size_mm' => ['0', 'mm']]],
            ['CLR-NOCTUA-NHD15', 'cpu-coolers', 'noctua', 'Noctua NH-D15 chromax.black Dual-Tower Cooler', 'مبرد هوائي نوكتوا NH-D15 أسود', 620000, 585000, false, false, 18, ['supported_sockets' => ['AM5, AM4, LGA1700', null], 'radiator_size_mm' => ['0', 'mm']]],
            ['CLR-LIANLI-GALAHAD-360', 'cpu-coolers', 'lian-li', 'Lian Li Galahad II Trinity 360 SL-INF AIO', 'مبرد مائي ليان لي جالاهاد 2 360 مم', 1150000, 1080000, false, false, 14, ['supported_sockets' => ['AM5, AM4, LGA1700', null], 'radiator_size_mm' => ['360', 'mm']]],

            // Monitors (5)
            ['MON-LG-27GP850', 'monitors', 'lg', 'LG UltraGear 27GP850-B 27" QHD 180Hz Nano IPS', 'شاشة إل جي ألترا جير 27 بوصة QHD 180Hz', 1850000, 1690000, true, false, 15, ['resolution' => ['2560x1440', null], 'refresh_rate_hz' => ['180', 'Hz']]],
            ['MON-LG-32GS95UE', 'monitors', 'lg', 'LG UltraGear 32" 4K OLED 240Hz Dual-Mode Monitor', 'شاشة إل جي 32 بوصة 4K OLED 240Hz', 6400000, 5990000, true, false, 6, ['resolution' => ['3840x2160', null], 'refresh_rate_hz' => ['240', 'Hz']]],
            ['MON-SAMSUNG-G7-28', 'monitors', 'samsung', 'Samsung Odyssey G7 28" 4K UHD 144Hz Gaming Monitor', 'شاشة سامسونج أوديسي G7 28 بوصة 4K', 2650000, 2450000, false, false, 12, ['resolution' => ['3840x2160', null], 'refresh_rate_hz' => ['144', 'Hz']]],
            ['MON-ASUS-XG27AQDMG', 'monitors', 'asus', 'ASUS ROG Strix OLED XG27AQDMG 27" 240Hz', 'شاشة أسوس روج OLED 27 بوصة 240Hz', 4150000, 3890000, false, false, 9, ['resolution' => ['2560x1440', null], 'refresh_rate_hz' => ['240', 'Hz']]],
            ['MON-MSI-G274QPF', 'monitors', 'msi', 'MSI G274QPF-QD 27" QHD 170Hz Quantum Dot', 'شاشة إم إس آي 27 بوصة QHD 170Hz', 1490000, 1380000, false, false, 20, ['resolution' => ['2560x1440', null], 'refresh_rate_hz' => ['170', 'Hz']]],

            // Peripherals (6)
            ['PER-LOGI-GPX2', 'peripherals', 'logitech', 'Logitech G PRO X SUPERLIGHT 2 Wireless Mouse', 'ماوس لوجيتك G PRO X سوبرلايت 2 اللاسلكي', 820000, 760000, true, false, 30, ['connectivity' => ['Lightspeed Wireless', null], 'weight_g' => ['60', 'g']]],
            ['PER-RAZER-VIPER-V3', 'peripherals', 'razer', 'Razer Viper V3 Pro Ultralight Esports Mouse', 'ماوس ريزر فايبر V3 برو', 860000, 795000, false, false, 22, ['connectivity' => ['HyperSpeed Wireless', null], 'weight_g' => ['54', 'g']]],
            ['PER-KEYCHRON-Q1PRO', 'peripherals', 'keychron', 'Keychron Q1 Pro QMK/VIA Wireless Custom Keyboard', 'كيبورد ميكانيكال كيرون Q1 برو اللاسلكي', 1050000, 980000, true, false, 18, ['layout' => ['75%', null], 'switches' => ['Gateron Jupiter Banana', null]]],
            ['PER-LOGI-GPROX2-HS', 'peripherals', 'logitech', 'Logitech G PRO X 2 Lightspeed Wireless Headset', 'سماعة لوجيتك G PRO X 2 اللاسلكية', 1290000, 1190000, false, false, 16, ['driver_mm' => ['50', 'mm'], 'connectivity' => ['Lightspeed / Bluetooth', null]]],
            ['PER-CVX-DESKMAT', 'peripherals', 'cave-x-originals', 'Cave X Cyber-Weave XL Control Deskmat (900x400mm)', 'باد ماوس كيف إكس سايبر XL 900x400', 140000, 115000, false, true, 75, ['dimensions' => ['900x400x4mm', null]]],
            ['PER-CVX-WRIST-REST', 'peripherals', 'cave-x-originals', 'Cave X Obsidian Memory Foam Wrist Rest', 'مسند معصم كيف إكس أوبسيديان', 95000, 79000, false, true, 60, ['material' => ['Memory Foam / Leatherette', null]]],
        ];

        $products = [];
        foreach ($specs as $index => [$sku, $catSlug, $brandSlug, $nameEn, $nameAr, $base, $sale, $featured, $caveOriginal, $stock, $attrs]) {
            $product = Product::firstOrCreate(['sku' => $sku], [
                'uuid' => (string) Str::uuid(),
                'category_id' => $categories[$catSlug]->id,
                'brand_id' => $brands[$brandSlug]->id,
                'slug' => Str::slug($nameEn).'-'.strtolower(Str::random(4)),
                'barcode' => '622000'.str_pad((string) ($index + 1), 6, '0', STR_PAD_LEFT),
                'name_en' => $nameEn,
                'name_ar' => $nameAr,
                'description_en' => "{$nameEn} — Genuine Egyptian warranty, stress-tested at Cave X Labs.",
                'description_ar' => "{$nameAr} — ضمان محلي معتمد ومختبر في معامل كيف إكس.",
                'base_price_piastres' => $base,
                'sale_price_piastres' => $sale,
                'is_active' => true,
                'is_featured' => $featured,
                'is_cave_original' => $caveOriginal,
                'warranty_months' => $caveOriginal ? 24 : 36,
            ]);

            ProductImage::firstOrCreate(['product_id' => $product->id, 'is_primary' => true], [
                'image_url' => $images[$catSlug] ?? $images['graphics-cards-gpu'],
                'sort_order' => 1,
            ]);

            foreach ($attrs as $key => [$val, $unit]) {
                ProductAttribute::firstOrCreate(['product_id' => $product->id, 'attribute_key' => $key], [
                    'attribute_value' => $val,
                    'attribute_unit' => $unit,
                    'is_filterable' => true,
                ]);
            }

            Inventory::firstOrCreate(['product_id' => $product->id], [
                'quantity_on_hand' => $stock,
                'quantity_reserved' => 0,
                'safety_stock_threshold' => 3,
            ]);

            $products[$sku] = $product;
        }

        return $products;
    }

    /**
     * @param  array<int, User>  $peers
     * @return array<int, Address>
     */
    private function seedAddresses(User $customer, array $peers): array
    {
        $addr1 = Address::firstOrCreate(['user_id' => $customer->id, 'street_address' => '90th North Street, Building 14B'], [
            'uuid' => (string) Str::uuid(),
            'recipient_name' => 'Omar Hassan',
            'phone' => '+201012345678',
            'building_no' => '14B',
            'floor_no' => '3',
            'apartment_no' => '302',
            'city' => 'New Cairo',
            'state_governorate' => 'Cairo',
            'postal_code' => '11835',
            'is_default' => true,
        ]);

        $addr2 = Address::firstOrCreate(['user_id' => $customer->id, 'street_address' => 'Smart Village, Building B12'], [
            'uuid' => (string) Str::uuid(),
            'recipient_name' => 'Omar Hassan (Work)',
            'phone' => '+201012345678',
            'building_no' => 'B12',
            'floor_no' => '1',
            'apartment_no' => '10',
            'city' => '6th of October / Sheikh Zayed',
            'state_governorate' => 'Giza',
            'postal_code' => '12577',
            'is_default' => false,
        ]);

        $addresses = [$addr1, $addr2];
        $extraLocs = [
            ['14th of May Bridge Rd, Smouha', 'Smouha', 'Alexandria', '21648'],
            ['El-Gaish Rd, San Stefano', 'San Stefano', 'Alexandria', '21599'],
            ['Road 9, Maadi', 'Maadi', 'Cairo', '11728'],
        ];

        foreach ($extraLocs as $i => [$street, $city, $gov, $zip]) {
            $owner = $peers[$i % count($peers)];
            $addresses[] = Address::firstOrCreate(['user_id' => $owner->id, 'street_address' => $street], [
                'uuid' => (string) Str::uuid(),
                'recipient_name' => $owner->name,
                'phone' => $owner->phone,
                'building_no' => (string) (10 + $i),
                'floor_no' => '2',
                'apartment_no' => '5',
                'city' => $city,
                'state_governorate' => $gov,
                'postal_code' => $zip,
                'is_default' => true,
            ]);
        }

        return $addresses;
    }

    /**
     * @param  array<string, Product>  $products
     */
    private function seedCartAndWishlist(User $customer, array $products): void
    {
        $cart = Cart::firstOrCreate(['user_id' => $customer->id]);
        foreach (['CPU-AMD-7800X3D', 'RAM-CORSAIR-DDR5-32G'] as $sku) {
            if (isset($products[$sku])) {
                CartItem::firstOrCreate(['cart_id' => $cart->id, 'product_id' => $products[$sku]->id], ['quantity' => 1]);
            }
        }

        foreach (['GPU-ASUS-4080S-16G', 'MON-LG-32GS95UE', 'PER-KEYCHRON-Q1PRO'] as $sku) {
            if (isset($products[$sku])) {
                Wishlist::firstOrCreate(['user_id' => $customer->id, 'product_id' => $products[$sku]->id]);
            }
        }
    }

    /**
     * @param  array<int, User>  $peers
     * @param  array<int, Address>  $addresses
     * @param  array<string, Product>  $products
     */
    private function seedOrders(User $customer, array $peers, array $addresses, array $products): void
    {
        $orderSpecs = [
            ['CVX-20261130-1001', $customer, $addresses[0], 'confirmed', 'paid', 'express', ['CPU-AMD-7800X3D', 'GPU-ASUS-4080S-16G']],
            ['CVX-20261130-1002', $customer, $addresses[1], 'delivered', 'paid', 'standard', ['SSD-SAMSUNG-990PRO-2TB', 'PER-LOGI-GPX2']],
            ['CVX-20261201-1003', $peers[0], $addresses[2], 'shipped', 'paid', 'express', ['MB-ASUS-B650E-E', 'RAM-CORSAIR-DDR5-32G']],
            ['CVX-20261201-1004', $peers[1], $addresses[3], 'packing', 'paid', 'standard', ['PSU-CORSAIR-RM850X', 'CASE-CVX-SENTINEL']],
            ['CVX-20261201-1005', $peers[2], $addresses[4], 'pending_payment', 'unpaid', 'standard', ['MON-LG-27GP850']],
        ];

        foreach ($orderSpecs as [$orderNumber, $user, $addr, $status, $payStatus, $delivery, $skus]) {
            $subtotal = 0;
            foreach ($skus as $sku) {
                $p = $products[$sku];
                $subtotal += $p->sale_price_piastres ?? $p->base_price_piastres;
            }
            $tax = (int) round($subtotal * 0.14);
            $total = $subtotal + $tax;

            $order = Order::firstOrCreate(['order_number' => $orderNumber], [
                'uuid' => (string) Str::uuid(),
                'user_id' => $user->id,
                'address_id' => $addr->id,
                'status' => $status,
                'payment_status' => $payStatus,
                'delivery_method' => $delivery,
                'currency' => 'EGP',
                'subtotal_piastres' => $subtotal,
                'discount_piastres' => 0,
                'shipping_fee_piastres' => 0,
                'tax_piastres' => $tax,
                'total_piastres' => $total,
                'notes' => 'Call recipient 15 minutes before arrival.',
            ]);

            foreach ($skus as $sku) {
                $p = $products[$sku];
                $unit = $p->sale_price_piastres ?? $p->base_price_piastres;
                OrderItem::firstOrCreate(['order_id' => $order->id, 'product_id' => $p->id], [
                    'snapshot_product_name' => $p->name_en,
                    'snapshot_sku' => $p->sku,
                    'snapshot_image_url' => $p->images->first()?->image_url,
                    'unit_price_piastres' => $unit,
                    'tax_rate_percent' => 14.00,
                    'quantity' => 1,
                    'total_piastres' => $unit,
                ]);
            }

            if ($order->statusHistory()->count() === 0) {
                OrderStatusHistory::create([
                    'order_id' => $order->id,
                    'previous_status' => null,
                    'new_status' => 'pending',
                    'note' => 'Order initiated by customer.',
                ]);
                if ($status !== 'pending_payment') {
                    OrderStatusHistory::create([
                        'order_id' => $order->id,
                        'previous_status' => 'pending',
                        'new_status' => $status,
                        'note' => "Order moved to {$status}.",
                    ]);
                }
            }

            if ($payStatus === 'paid') {
                Payment::firstOrCreate(['order_id' => $order->id], [
                    'uuid' => (string) Str::uuid(),
                    'transaction_id' => 'PMOB_TXN_'.strtoupper(Str::random(8)),
                    'gateway' => 'paymob',
                    'payment_method' => 'card',
                    'amount_piastres' => $total,
                    'currency' => 'EGP',
                    'status' => 'completed',
                    'raw_payload' => ['card_last4' => '4242', 'brand' => 'Visa'],
                ]);
            }
        }
    }

    /**
     * @param  array<int, User>  $peers
     * @param  array<string, Product>  $products
     */
    private function seedSavedBuilds(User $customer, array $peers, array $products): void
    {
        $buildConfigs = [
            ['CVX-RIG-ALPHA1', $customer, 'God Tier 4K Cyber Battlestation', 510, 750, [
                'cpu' => 'CPU-AMD-7800X3D', 'motherboard' => 'MB-ASUS-B650E-E', 'ram' => 'RAM-CORSAIR-DDR5-32G',
                'gpu' => 'GPU-ASUS-4080S-16G', 'storage' => 'SSD-SAMSUNG-990PRO-2TB', 'psu' => 'PSU-CORSAIR-RM850X',
                'case' => 'CASE-CVX-SENTINEL', 'cooler' => 'CLR-NZXT-KRAKEN-360',
            ]],
            ['CVX-RIG-CREATOR', $customer, 'Content Creator 4090 Workstation', 640, 1000, [
                'cpu' => 'CPU-AMD-7950X3D', 'motherboard' => 'MB-GIGA-B650-AORUS', 'ram' => 'RAM-GSKILL-Z5-64G',
                'gpu' => 'GPU-ASUS-4090-24G', 'storage' => 'SSD-CRUCIAL-T700-2TB', 'psu' => 'PSU-CORSAIR-RM1000X',
                'case' => 'CASE-LIANLI-O11D-EVO', 'cooler' => 'CLR-CORSAIR-H150I',
            ]],
            ['CVX-RIG-INTEL14', $peers[0], 'Intel 14700K 1440p Competitive Rig', 480, 850, [
                'cpu' => 'CPU-INTEL-14700K', 'motherboard' => 'MB-MSI-Z790-TOMAHAWK', 'ram' => 'RAM-GSKILL-Z5-32G',
                'gpu' => 'GPU-MSI-4070TIS-16G', 'storage' => 'SSD-WD-SN850X-2TB', 'psu' => 'PSU-SEASONIC-GX850',
                'case' => 'CASE-NZXT-H9-FLOW', 'cooler' => 'CLR-DEEPCOOL-LS720',
            ]],
            ['CVX-RIG-ESPORTS', $peers[1], '1080p/1440p Value Esports Build', 290, 650, [
                'cpu' => 'CPU-INTEL-13400F', 'motherboard' => 'MB-GIGA-B760M-DS3H', 'ram' => 'RAM-KINGSTON-DDR4-16G',
                'gpu' => 'GPU-GIGA-4060-8G', 'storage' => 'SSD-KINGSTON-NV2-1TB', 'psu' => 'PSU-DEEPCOOL-PK650D',
                'case' => 'CASE-DEEPCOOL-CH370', 'cooler' => 'CLR-DEEPCOOL-AK620',
            ]],
            ['CVX-RIG-TEAMRED', $peers[2], 'All-AMD Radeon 7900 XTX Beast', 545, 850, [
                'cpu' => 'CPU-AMD-7600X', 'motherboard' => 'MB-MSI-B650M-MORTAR', 'ram' => 'RAM-KINGSTON-FURY-32G',
                'gpu' => 'GPU-AMD-7900XTX-24G', 'storage' => 'SSD-SAMSUNG-990PRO-1TB', 'psu' => 'PSU-CORSAIR-RM850X',
                'case' => 'CASE-LIANLI-LANCOOL-216', 'cooler' => 'CLR-LIANLI-GALAHAD-360',
            ]],
        ];

        foreach ($buildConfigs as [$code, $owner, $title, $tdp, $psuW, $slots]) {
            $totalPrice = 0;
            foreach ($slots as $sku) {
                $p = $products[$sku];
                $totalPrice += $p->sale_price_piastres ?? $p->base_price_piastres;
            }

            $build = SavedBuild::firstOrCreate(['share_code' => $code], [
                'uuid' => (string) Str::uuid(),
                'user_id' => $owner->id,
                'title' => $title,
                'description' => "{$title} — Verified compatible by Cave X CompatibilityEngine.",
                'total_price_piastres' => $totalPrice,
                'total_tdp_watts' => $tdp,
                'recommended_psu_watts' => $psuW,
                'is_compatible' => true,
                'compatibility_notes' => [
                    ['key' => 'socket', 'status' => 'pass', 'title' => 'Socket Verified', 'description' => 'CPU and Motherboard sockets match.'],
                    ['key' => 'power', 'status' => 'pass', 'title' => 'PSU Headroom Cleared', 'description' => "{$psuW}W PSU comfortably covers {$tdp}W TDP."],
                ],
            ]);

            foreach ($slots as $slotKey => $sku) {
                $p = $products[$sku];
                SavedBuildItem::firstOrCreate([
                    'saved_build_id' => $build->id,
                    'slot_key' => $slotKey,
                ], [
                    'product_id' => $p->id,
                    'quantity' => 1,
                    'unit_price_piastres' => $p->sale_price_piastres ?? $p->base_price_piastres,
                ]);
            }
        }
    }

    /**
     * @param  array<int, User>  $peers
     */
    private function seedNotifications(User $customer, array $peers): void
    {
        if (DB::table('notifications')->where('notifiable_id', $customer->id)->count() >= 5) {
            return;
        }

        $items = [
            ['order_status', 'Order Confirmed', 'Your order CVX-20261130-1001 is confirmed and awaiting technician testing.', 'check_circle', '/orders/CVX-20261130-1001', null],
            ['order_status', 'Rig Assembled & Testing', 'Your custom build CVX-20261130-1001 passed 100% thermal benchmarks.', 'precision_manufacturing', '/orders/CVX-20261130-1001', null],
            ['promo', 'New GPU Drop Alert', 'ASUS ROG Strix RTX 4080 Super now available in flash clearance.', 'bolt', '/catalog', now()->subMinutes(30)],
            ['nexus_offer', 'New Offer on Nexus', 'Karim El-Masry sent an offer of 24,500 EGP on your listing.', 'local_offer', '/nexus/offers', null],
            ['nexus_meetup', 'Safe Meetup Confirmed', 'Meetup at Cairo Festival City Mall is confirmed for tomorrow at 6:00 PM.', 'location_on', '/nexus/deals', null],
        ];

        $rows = [];
        foreach ($items as $i => [$type, $title, $body, $icon, $url, $readAt]) {
            $rows[] = [
                'id' => (string) Str::uuid(),
                'type' => 'App\\Notifications\\OrderStatusUpdatedNotification',
                'notifiable_type' => User::class,
                'notifiable_id' => $customer->id,
                'data' => json_encode(['type' => $type, 'title' => $title, 'body' => $body, 'icon' => $icon, 'action_url' => $url]),
                'read_at' => $readAt,
                'created_at' => now()->subHours(5 - $i),
                'updated_at' => now(),
            ];
        }

        foreach ($peers as $i => $peer) {
            $rows[] = [
                'id' => (string) Str::uuid(),
                'type' => 'App\\Notifications\\OrderStatusUpdatedNotification',
                'notifiable_type' => User::class,
                'notifiable_id' => $peer->id,
                'data' => json_encode(['type' => 'nexus_message', 'title' => 'New Nexus Message', 'body' => 'You have a new message regarding your hardware listing.', 'icon' => 'chat', 'action_url' => '/nexus/chat']),
                'read_at' => null,
                'created_at' => now()->subHours($i + 1),
                'updated_at' => now(),
            ];
        }

        DB::table('notifications')->insert($rows);
    }

    /**
     * Seed 55+ Nexus P2P Listings across Cairo & Alexandria.
     *
     * @param  array<int, User>  $peers
     * @return array<int, NexusListing>
     */
    private function seedNexusListings(User $customer, array $peers): array
    {
        $sellers = array_merge([$customer], $peers);
        $locations = [
            ['Nasr City', 'Cairo'],
            ['New Cairo', 'Cairo'],
            ['Maadi', 'Cairo'],
            ['Heliopolis', 'Cairo'],
            ['Zamalek', 'Cairo'],
            ['6th of October', 'Cairo'],
            ['Smouha', 'Alexandria'],
            ['San Stefano', 'Alexandria'],
            ['Stanley', 'Alexandria'],
            ['Gleem', 'Alexandria'],
            ['Miami', 'Alexandria'],
            ['Sidi Gaber', 'Alexandria'],
        ];

        $templates = [
            [ListingCategory::Gpu, 'RTX 4070 Super Founders Edition 12GB', 27500, ['vram' => '12GB GDDR6X', 'warranty' => '22 months left']],
            [ListingCategory::Gpu, 'ASUS TUF RTX 3080 10GB OC Clean', 19500, ['vram' => '10GB GDDR6X', 'temps' => '67C max FurMark']],
            [ListingCategory::Gpu, 'MSI Gaming X Trio RTX 4080 16GB', 43000, ['vram' => '16GB GDDR6X', 'box' => 'Full box + receipt']],
            [ListingCategory::Gpu, 'Sapphire Nitro+ RX 7800 XT 16GB', 23500, ['vram' => '16GB GDDR6', 'condition' => 'Mint']],
            [ListingCategory::Gpu, 'Gigabyte RTX 3060 Ti Vision White', 13200, ['vram' => '8GB GDDR6', 'color' => 'White']],
            [ListingCategory::Gpu, 'Zotac RTX 4060 Twin Edge 8GB Sealed', 14800, ['vram' => '8GB', 'sealed' => 'Yes']],
            [ListingCategory::Cpu, 'AMD Ryzen 7 7800X3D Tray + Receipt', 17800, ['socket' => 'AM5', 'cores' => '8C/16T']],
            [ListingCategory::Cpu, 'Intel Core i7-13700K Boxed', 15500, ['socket' => 'LGA1700', 'cores' => '16C/24T']],
            [ListingCategory::Cpu, 'AMD Ryzen 5 5600X with Wraith Cooler', 5800, ['socket' => 'AM4', 'cores' => '6C/12T']],
            [ListingCategory::Cpu, 'Intel Core i5-12400F Like New', 4900, ['socket' => 'LGA1700', 'cores' => '6C/12T']],
            [ListingCategory::Cpu, 'AMD Ryzen 9 7900X 12-Core', 18200, ['socket' => 'AM5', 'cores' => '12C/24T']],
            [ListingCategory::Motherboard, 'ASUS ROG Strix B650-A Gaming WiFi', 10500, ['socket' => 'AM5', 'ram' => 'DDR5']],
            [ListingCategory::Motherboard, 'MSI MAG B550 Tomahawk Max WiFi', 6400, ['socket' => 'AM4', 'ram' => 'DDR4']],
            [ListingCategory::Motherboard, 'Gigabyte Z790 AORUS Elite AX', 11800, ['socket' => 'LGA1700', 'ram' => 'DDR5']],
            [ListingCategory::Motherboard, 'ASRock B650M Pro RS WiFi mATX', 7200, ['socket' => 'AM5', 'ram' => 'DDR5']],
            [ListingCategory::Ram, 'Corsair Vengeance 32GB DDR5 6000MHz', 4600, ['capacity' => '32GB', 'type' => 'DDR5']],
            [ListingCategory::Ram, 'G.Skill Trident Z RGB 32GB DDR4 3600', 3200, ['capacity' => '32GB', 'type' => 'DDR4']],
            [ListingCategory::Ram, 'Kingston Fury Beast 16GB DDR5 5600', 2400, ['capacity' => '16GB', 'type' => 'DDR5']],
            [ListingCategory::Ram, 'TeamGroup T-Force Delta 32GB DDR5', 4300, ['capacity' => '32GB', 'type' => 'DDR5']],
            [ListingCategory::Storage, 'Samsung 980 PRO 1TB NVMe Gen4', 3600, ['capacity' => '1TB', 'health' => '99% CrystalDisk']],
            [ListingCategory::Storage, 'WD Black SN850X 2TB Heatsink', 6900, ['capacity' => '2TB', 'health' => '100%']],
            [ListingCategory::Storage, 'Crucial P3 Plus 1TB NVMe SSD', 2600, ['capacity' => '1TB', 'interface' => 'PCIe 4.0']],
            [ListingCategory::Storage, 'Seagate BarraCuda 4TB 3.5" HDD', 2900, ['capacity' => '4TB', 'health' => '100%']],
            [ListingCategory::Psu, 'Corsair RM850x 850W Gold Modular', 5200, ['wattage' => '850W', 'cables' => 'Complete']],
            [ListingCategory::Psu, 'Seasonic Focus GX-750 80+ Gold', 4400, ['wattage' => '750W', 'warranty' => '8 years left']],
            [ListingCategory::Psu, 'EVGA SuperNOVA 1000 G6 80+ Gold', 6800, ['wattage' => '1000W', 'modular' => 'Full']],
            [ListingCategory::Case, 'Lian Li O11 Dynamic Mini Snow White', 4900, ['color' => 'White', 'glass' => 'Scratch-free']],
            [ListingCategory::Case, 'NZXT H5 Flow Matte Black', 3400, ['airflow' => 'Mesh', 'fans' => '2x 120mm']],
            [ListingCategory::Case, 'Corsair 5000D Airflow Black', 5800, ['form_factor' => 'ATX', 'fans' => '3x included']],
            [ListingCategory::Cooling, 'NZXT Kraken Z63 280mm LCD AIO', 6500, ['radiator' => '280mm', 'display' => 'LCD']],
            [ListingCategory::Cooling, 'Arctic Liquid Freezer II 360', 4800, ['radiator' => '360mm', 'mount' => 'AM5/LGA1700']],
            [ListingCategory::Cooling, 'Noctua NH-U12A chromax.black', 3900, ['type' => 'Air', 'fans' => '2x NF-A12x25']],
            [ListingCategory::Monitor, 'ASUS TUF VG27AQ 27" 1440p 165Hz', 10500, ['panel' => 'IPS', 'dead_pixels' => '0']],
            [ListingCategory::Monitor, 'BenQ ZOWIE XL2546K 240Hz DyAc+', 14200, ['panel' => 'TN 240Hz', 'esports' => 'Yes']],
            [ListingCategory::Monitor, 'Samsung Odyssey G5 34" Ultrawide', 13800, ['resolution' => '3440x1440', 'curve' => '1000R']],
            [ListingCategory::Monitor, 'LG 27GL850 Nano IPS 144Hz', 9800, ['panel' => 'Nano IPS', 'box' => 'Included']],
            [ListingCategory::Peripheral, 'Wooting 60HE+ Rapid Trigger Keyboard', 8900, ['switches' => 'Lekker L60', 'condition' => 'Like New']],
            [ListingCategory::Peripheral, 'Logitech G Pro X Superlight White', 4200, ['skates' => 'Corepad', 'weight' => '63g']],
            [ListingCategory::Peripheral, 'Razer BlackShark V2 Pro 2023', 6100, ['wireless' => 'Yes', 'mic' => 'Included']],
            [ListingCategory::Peripheral, 'Elgato Stream Deck MK.2 15-Key', 5400, ['keys' => '15 LCD', 'box' => 'Yes']],
            [ListingCategory::FullRig, 'RTX 4070 + Ryzen 7600X Complete PC', 54000, ['gpu' => 'RTX 4070', 'ram' => '32GB DDR5']],
            [ListingCategory::FullRig, 'RTX 3060 Ti + i5-13400F Gaming Rig', 35500, ['gpu' => 'RTX 3060 Ti', 'ssd' => '1TB NVMe']],
            [ListingCategory::FullRig, 'RX 7800 XT + 7800X3D 1440p Build', 62000, ['gpu' => 'RX 7800 XT', 'cpu' => '7800X3D']],
            [ListingCategory::Other, 'Elgato Cam Link 4K Capture Card', 4100, ['interface' => 'USB 3.0', 'max' => '4K30']],
            [ListingCategory::Other, 'CableMod Pro ModMesh Sleeved Kit', 1800, ['color' => 'Carbon', 'psu' => 'Corsair Type 4']],
        ];

        // Generate 56 listings (45 templates + 11 additional variations)
        $conditions = ListingCondition::cases();
        $listings = [];

        for ($i = 0; $i < 56; $i++) {
            $tpl = $templates[$i % count($templates)];
            [$cat, $baseTitle, $basePrice, $specs] = $tpl;
            $suffix = $i >= count($templates) ? ' #'.($i - count($templates) + 2) : '';
            $title = $baseTitle.$suffix;
            $seller = $sellers[$i % count($sellers)];
            [$city, $gov] = $locations[$i % count($locations)];
            $cond = $conditions[$i % count($conditions)];
            $status = match (true) {
                $i % 14 === 13 => ListingStatus::Sold,
                $i % 11 === 10 => ListingStatus::Reserved,
                default => ListingStatus::Active,
            };

            $slug = Str::slug($title).'-'.($i + 1);
            $listing = NexusListing::firstOrCreate(['slug' => $slug], [
                'user_id' => $seller->id,
                'title' => $title,
                'description' => "{$title} available for inspection and testing in {$city}, {$gov}. Meetup at a verified Cave X Safe Spot preferred.",
                'category' => $cat,
                'condition' => $cond,
                'status' => $status,
                'price' => $basePrice + (($i % 5) * 250),
                'is_negotiable' => $i % 4 !== 0,
                'city' => $city,
                'governorate' => $gov,
                'specs' => $specs,
                'images' => ['https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80'],
                'views_count' => 25 + ($i * 7),
                'sold_at' => $status === ListingStatus::Sold ? now()->subDays(2) : null,
            ]);

            $listings[] = $listing;
        }

        return $listings;
    }

    /**
     * Seed Nexus conversations, messages, offers, deals, meetups, reviews, and bookmarks.
     *
     * @param  array<int, User>  $peers
     * @param  array<int, NexusListing>  $listings
     */
    private function seedNexusActivity(User $customer, array $peers, array $listings): void
    {
        $safeSpots = SafeMeetupSpot::all();

        for ($i = 0; $i < 10; $i++) {
            $listing = $listings[$i];
            $sellerId = $listing->user_id;
            $buyer = $sellerId === $customer->id ? $peers[$i % count($peers)] : $customer;

            if ($buyer->id === $sellerId) {
                continue;
            }

            $conv = NexusConversation::firstOrCreate([
                'listing_id' => $listing->id,
                'buyer_id' => $buyer->id,
                'seller_id' => $sellerId,
            ], [
                'last_message_at' => now()->subMinutes(30 - $i),
                'buyer_unread_count' => $i % 2,
                'seller_unread_count' => ($i + 1) % 2,
            ]);

            if ($conv->messages()->count() === 0) {
                $m1 = NexusMessage::create([
                    'conversation_id' => $conv->id,
                    'sender_id' => $buyer->id,
                    'client_uuid' => (string) Str::uuid(),
                    'type' => 'text',
                    'body' => "Salam! Is {$listing->title} still available? Can we test it at a safe spot?",
                ]);
                $m2 = NexusMessage::create([
                    'conversation_id' => $conv->id,
                    'sender_id' => $sellerId,
                    'client_uuid' => (string) Str::uuid(),
                    'type' => 'text',
                    'body' => 'Wa alaykum salam! Yes, still available and works 100%. Happy to meet in '.$listing->city.'.',
                ]);
                $conv->update(['last_message_id' => $m2->id, 'last_message_at' => now()->subMinutes(15)]);
            }

            $offerAmount = round((float) $listing->price * 0.92, 2);
            $offerStatus = match (true) {
                $i < 5 => OfferStatus::Accepted,
                $i < 8 => OfferStatus::Pending,
                default => OfferStatus::Rejected,
            };

            $offer = NexusOffer::firstOrCreate([
                'listing_id' => $listing->id,
                'buyer_id' => $buyer->id,
                'conversation_id' => $conv->id,
            ], [
                'offered_by' => $buyer->id,
                'amount' => $offerAmount,
                'message' => 'Can pick up today at a Cave X Safe Spot.',
                'status' => $offerStatus,
                'responded_at' => $offerStatus !== OfferStatus::Pending ? now()->subHours(2) : null,
            ]);

            if ($offerStatus === OfferStatus::Accepted) {
                $dealStatus = match ($i) {
                    0, 1 => DealStatus::Completed,
                    2 => DealStatus::MeetupConfirmed,
                    3 => DealStatus::MeetupProposed,
                    default => DealStatus::OfferAccepted,
                };

                $deal = NexusDeal::firstOrCreate(['offer_id' => $offer->id], [
                    'listing_id' => $listing->id,
                    'buyer_id' => $buyer->id,
                    'seller_id' => $sellerId,
                    'agreed_price' => $offerAmount,
                    'status' => $dealStatus,
                    'completed_at' => $dealStatus === DealStatus::Completed ? now()->subDay() : null,
                ]);

                if ($safeSpots->isNotEmpty() && in_array($dealStatus, [DealStatus::Completed, DealStatus::MeetupConfirmed, DealStatus::MeetupProposed], true)) {
                    $spot = $safeSpots[$i % $safeSpots->count()];
                    $meetupStatus = $dealStatus === DealStatus::MeetupProposed ? MeetupStatus::Proposed : MeetupStatus::Accepted;

                    NexusMeetup::firstOrCreate(['deal_id' => $deal->id], [
                        'proposed_by' => $buyer->id,
                        'safe_spot_id' => $spot->id,
                        'place_name' => $spot->name,
                        'address' => $spot->address,
                        'lat' => $spot->lat,
                        'lng' => $spot->lng,
                        'scheduled_at' => $dealStatus === DealStatus::Completed ? now()->subDay() : now()->addDays(2),
                        'note' => 'Meet near the main security desk.',
                        'status' => $meetupStatus,
                        'buyer_arrived_at' => $dealStatus === DealStatus::Completed ? now()->subDay() : null,
                        'seller_arrived_at' => $dealStatus === DealStatus::Completed ? now()->subDay() : null,
                    ]);
                }

                if ($dealStatus === DealStatus::Completed) {
                    NexusReview::firstOrCreate([
                        'deal_id' => $deal->id,
                        'reviewer_id' => $buyer->id,
                    ], [
                        'reviewee_id' => $sellerId,
                        'rating' => 5,
                        'comment' => 'Smooth meetup, hardware matched description and passed benchmarks.',
                        'tags' => ['punctual', 'accurate_description', 'friendly'],
                        'published_at' => now()->subHours(12),
                    ]);
                }
            }
        }

        // Bookmarks for customer
        foreach (array_slice($listings, 0, 8) as $listing) {
            if ($listing->user_id !== $customer->id) {
                NexusListingBookmark::firstOrCreate([
                    'user_id' => $customer->id,
                    'listing_id' => $listing->id,
                ]);
            }
        }
    }
}
