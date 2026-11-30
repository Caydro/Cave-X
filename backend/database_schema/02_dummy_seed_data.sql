-- ==============================================================================
-- CAVE X E-COMMERCE & HARDWARE PLATFORM
-- Production-Ready Dummy Seed Data (Egypt Market / EGP Minor Units)
-- ==============================================================================

SET FOREIGN_KEY_CHECKS = 0;

-- 1. USERS
INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Cave X Super Admin', 'admin@cavex.store', '+201000000001', '$2y$12$K8yR2V5zN9yN6gKjPq6z4.xK1Q0/6L4O9l4O.EwS9f9sK7w8Q9nKq', 'active', NOW(), NOW()),
(2, 'Ahmed Staff', 'staff@cavex.store', '+201000000002', '$2y$12$K8yR2V5zN9yN6gKjPq6z4.xK1Q0/6L4O9l4O.EwS9f9sK7w8Q9nKq', 'active', NOW(), NOW()),
(3, 'Omar Customer', 'customer@cavex.store', '+201012345678', '$2y$12$K8yR2V5zN9yN6gKjPq6z4.xK1Q0/6L4O9l4O.EwS9f9sK7w8Q9nKq', 'active', NOW(), NOW());

-- 2. ADDRESSES (Egypt Governorates)
INSERT INTO `addresses` (`id`, `uuid`, `user_id`, `recipient_name`, `phone`, `street_address`, `building_no`, `floor_no`, `apartment_no`, `city`, `state_governorate`, `postal_code`, `is_default`, `created_at`, `updated_at`) VALUES
(1, UUID(), 3, 'Omar Customer', '+201012345678', '90th North Street, New Cairo', '14B', '3', '302', 'New Cairo', 'Cairo', '11835', 1, NOW(), NOW()),
(2, UUID(), 3, 'Omar Work', '+201012345678', 'Smart Village, Building B12', 'B12', '1', '10', 'Sheikh Zayed', 'Giza', '12577', 0, NOW(), NOW());

-- 3. BRANDS
INSERT INTO `brands` (`id`, `uuid`, `slug`, `name`, `logo_url`, `website`, `is_active`, `created_at`, `updated_at`) VALUES
(1, UUID(), 'cave-x-originals', 'Cave X Originals', '/images/brands/cavex.png', 'https://cavex.store', 1, NOW(), NOW()),
(2, UUID(), 'nvidia', 'NVIDIA', '/images/brands/nvidia.png', 'https://nvidia.com', 1, NOW(), NOW()),
(3, UUID(), 'amd', 'AMD', '/images/brands/amd.png', 'https://amd.com', 1, NOW(), NOW()),
(4, UUID(), 'intel', 'Intel', '/images/brands/intel.png', 'https://intel.com', 1, NOW(), NOW()),
(5, UUID(), 'asus', 'ASUS ROG', '/images/brands/asus.png', 'https://rog.asus.com', 1, NOW(), NOW()),
(6, UUID(), 'corsair', 'Corsair', '/images/brands/corsair.png', 'https://corsair.com', 1, NOW(), NOW()),
(7, UUID(), 'samsung', 'Samsung', '/images/brands/samsung.png', 'https://samsung.com', 1, NOW(), NOW()),
(8, UUID(), 'raspberry-pi', 'Raspberry Pi', '/images/brands/raspberrypi.png', 'https://raspberrypi.com', 1, NOW(), NOW());

-- 4. CATEGORIES
INSERT INTO `categories` (`id`, `uuid`, `parent_id`, `slug`, `name_en`, `name_ar`, `sort_order`, `is_active`, `created_at`, `updated_at`) VALUES
(1, UUID(), NULL, 'pc-components', 'PC Components', 'قطع الحواسيب', 1, 1, NOW(), NOW()),
(2, UUID(), 1, 'processors-cpu', 'Processors (CPU)', 'المعالجات المركزية', 1, 1, NOW(), NOW()),
(3, UUID(), 1, 'graphics-cards-gpu', 'Graphics Cards (GPU)', 'كروت الشاشة', 2, 1, NOW(), NOW()),
(4, UUID(), 1, 'motherboards', 'Motherboards', 'اللوحات الأم', 3, 1, NOW(), NOW()),
(5, UUID(), 1, 'memory-ram', 'Memory (RAM)', 'ذاكرة الرام', 4, 1, NOW(), NOW()),
(6, UUID(), 1, 'storage-ssd', 'Storage (SSD & HDD)', 'وسائط التخزين', 5, 1, NOW(), NOW()),
(7, UUID(), 1, 'power-supplies-psu', 'Power Supplies (PSU)', 'مزودات الطاقة', 6, 1, NOW(), NOW()),
(8, UUID(), 1, 'cases', 'PC Cases & Chassis', 'صناديق الحواسيب', 7, 1, NOW(), NOW()),
(9, UUID(), 1, 'cooling', 'Cooling & Fans', 'التبريد والمراوح', 8, 1, NOW(), NOW()),
(10, UUID(), NULL, 'dev-boards-iot', 'Dev Boards & IoT', 'لوحات التطوير وإنترنت الأشياء', 2, 1, NOW(), NOW()),
(11, UUID(), NULL, 'maker-tools', 'Maker Tools & Soldering', 'أدوات الصناع واللحام', 3, 1, NOW(), NOW()),
(12, UUID(), NULL, 'cave-x-gear', 'Cave X Originals Gear', 'منتجات كيف إكس الأصلية', 4, 1, NOW(), NOW());

-- 5. PRODUCTS
INSERT INTO `products` (`id`, `uuid`, `category_id`, `brand_id`, `slug`, `sku`, `barcode`, `name_en`, `name_ar`, `description_en`, `description_ar`, `base_price_piastres`, `sale_price_piastres`, `is_active`, `is_featured`, `is_cave_original`, `created_at`, `updated_at`) VALUES
(1, UUID(), 2, 3, 'amd-ryzen-7-7800x3d', 'CPU-AMD-7800X3D', '730143314930', 'AMD Ryzen 7 7800X3D Processor', 'معالج أيه إم دي رايزن 7 7800X3D', '8 Cores, 16 Threads with 3D V-Cache Technology, AM5 Socket.', 'معالج الألعاب الأقوى بتقنية 3D V-Cache، 8 أنوية و16 مسار لسوكيت AM5.', 2250000, 2099900, 1, 1, 0, NOW(), NOW()),
(2, UUID(), 3, 5, 'asus-rog-strix-geforce-rtx-4080-super-16gb', 'GPU-ASUS-4080S-16G', '471138743128', 'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC', 'كارت شاشة أسوس روج ستريكس آر تي إكس 4080 سوبر 16 جيجا', 'Next-gen Ada Lovelace architecture with axial-tech triple fan cooling.', 'معمارية آدا لوفليس المتطورة مع نظام تبريد محوري ثلاثي فائق الهدوء.', 5600000, 4999900, 1, 1, 0, NOW(), NOW()),
(3, UUID(), 4, 5, 'asus-rog-strix-x670e-e-gaming-wifi', 'MB-ASUS-X670E-E', '471108188192', 'ASUS ROG Strix X670E-E Gaming WiFi Motherboard', 'لوحة أم أسوس روج ستريكس X670E-E جيمينج واي فاي', 'Socket AM5, PCIe 5.0, DDR5, 18+2 power stages, WiFi 6E.', 'سوكيت AM5، تدعم DDR5 ومنفذ PCIe 5.0، مع 18+2 مرحلة طاقة وواي فاي 6E.', 2650000, NULL, 1, 0, 0, NOW(), NOW()),
(4, UUID(), 5, 6, 'corsair-vengeance-rgb-32gb-ddr5-6000mhz', 'RAM-COR-32G-6000', '840006699118', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz CL30', 'رامات كورسير فينجنس آر جي بي 32 جيجا DDR5 6000MHz', 'Optimized for AMD EXPO and Intel XMP, dynamic ten-zone RGB.', 'مُحسنة لتقنية AMD EXPO مع توقيت منخفض CL30 وإضاءة RGB بعشر مناطق.', 780000, 720000, 1, 1, 0, NOW(), NOW()),
(5, UUID(), 6, 7, 'samsung-990-pro-2tb-nvme-pcie-4-ssd', 'SSD-SAM-990P-2TB', '887276711584', 'Samsung 990 PRO 2TB NVMe M.2 PCIe Gen4 SSD', 'وحدة تخزين سامسونج 990 برو 2 تيرابايت M.2 Gen4', 'Read speeds up to 7,450 MB/s for extreme gaming and content creation.', 'سرعات قراءة تصل إلى 7450 ميجابايت/ثانية لأعلى كفاءة في الألعاب والبرامج.', 980000, 890000, 1, 0, 0, NOW(), NOW()),
(6, UUID(), 7, 6, 'corsair-rm850x-shift-850w-gold-modular-psu', 'PSU-COR-RM850X-SH', '840006649199', 'Corsair RM850x SHIFT 850W 80 PLUS Gold Fully Modular PSU', 'باور سبلاي كورسير 850 واط جولد موديلار كامل', 'Side cable interface for cleaner PC builds, ATX 3.0 & PCIe 5.0 certified.', 'منافذ جانبية متطورة لتنظيم الكابلات، متوافق مع معايير ATX 3.0 و PCIe 5.0.', 840000, NULL, 1, 0, 0, NOW(), NOW()),
(7, UUID(), 8, 1, 'cave-x-sentinel-v2-mid-tower-case', 'CASE-CVX-SENTINEL', '622123456789', 'Cave X Sentinel V2 Cyber-Chassis Mid-Tower', 'كيسة حاسوب كيف إكس سنتينل V2 سايبر ميد تاور', 'Ultra-airflow front mesh with integrated ARGB matrix, supports 420mm GPUs.', 'واجهة شبكية فائقة التهوية مع شاشة ماتريكس رقمية ودعم كروت حتى 420 مم.', 520000, 460000, 1, 1, 1, NOW(), NOW()),
(8, UUID(), 10, 8, 'raspberry-pi-5-8gb-ram', 'DEV-RPI-5-8GB', '061758840558', 'Raspberry Pi 5 Single Board Computer 8GB RAM', 'كمبيوتر لوحي رازبيري باي 5 بذاكرة 8 جيجابايت', 'Quad-core 64-bit Arm Cortex-A76 processor at 2.4GHz, dual 4Kp60 HDMI.', 'معالج رباعي النواة بتردد 2.4 جيجاهرتز ومخرجي شاشة 4K ومنفذ PCIe.', 510000, NULL, 1, 1, 0, NOW(), NOW()),
(9, UUID(), 12, 1, 'cave-x-pro-soldering-station-ts101', 'TOOL-CVX-TS101', '622987654321', 'Cave X Precision Smart Soldering Station 65W', 'محطة لحام كيف إكس الذكية 65 واط بمنفذ تايب سي', 'PD 65W Type-C powered, OLED screen, micro-precision tip for PCB work.', 'تعمل بمنفذ Type-C بقوة 65 واط وشاشة OLED لعمليات لحام البوردات الدقيقة.', 240000, 199900, 1, 1, 1, NOW(), NOW());

-- 6. PRODUCT ATTRIBUTES & TECHNICAL SPECIFICATIONS (For PC Builder Engine)
INSERT INTO `product_attributes` (`product_id`, `attribute_key`, `attribute_value`, `attribute_unit`, `is_filterable`) VALUES
-- CPU: AMD 7800X3D
(1, 'socket', 'AM5', NULL, 1),
(1, 'tdp_watts', '120', 'W', 1),
(1, 'cores', '8', NULL, 1),
(1, 'threads', '16', NULL, 1),
(1, 'integrated_gpu', 'AMD Radeon Graphics', NULL, 1),
(1, 'memory_type', 'DDR5', NULL, 1),

-- GPU: ASUS ROG Strix 4080 Super
(2, 'chipset', 'RTX 4080 SUPER', NULL, 1),
(2, 'vram_gb', '16', 'GB', 1),
(2, 'length_mm', '357', 'mm', 1),
(2, 'tdp_watts', '320', 'W', 1),
(2, 'power_connectors', '1x 16-pin (12VHPWR)', NULL, 0),
(2, 'slot_width', '3.5', 'Slots', 0),

-- Motherboard: ASUS X670E-E
(3, 'socket', 'AM5', NULL, 1),
(3, 'chipset', 'AMD X670E', NULL, 1),
(3, 'form_factor', 'ATX', NULL, 1),
(3, 'memory_type', 'DDR5', NULL, 1),
(3, 'memory_slots', '4', NULL, 1),
(3, 'max_memory_gb', '192', 'GB', 0),
(3, 'pcie_version', 'PCIe 5.0', NULL, 1),

-- RAM: Corsair 32GB DDR5
(4, 'memory_type', 'DDR5', NULL, 1),
(4, 'capacity_gb', '32', 'GB', 1),
(4, 'speed_mhz', '6000', 'MHz', 1),
(4, 'modules', '2x 16GB', NULL, 1),

-- Case: Cave X Sentinel V2
(7, 'supported_form_factors', 'ATX, Micro-ATX, Mini-ITX', NULL, 1),
(7, 'max_gpu_length_mm', '420', 'mm', 1),
(7, 'max_cooler_height_mm', '185', 'mm', 1),

-- PSU: Corsair RM850x
(6, 'wattage', '850', 'W', 1),
(6, 'form_factor', 'ATX', NULL, 1),
(6, 'efficiency', '80 PLUS Gold', NULL, 1);

-- 7. INVENTORIES (Real-time stock)
INSERT INTO `inventories` (`product_id`, `variant_id`, `quantity_on_hand`, `quantity_reserved`, `safety_stock_threshold`) VALUES
(1, NULL, 45, 0, 5),
(2, NULL, 12, 1, 2),
(3, NULL, 28, 0, 3),
(4, NULL, 80, 0, 10),
(5, NULL, 150, 0, 15),
(6, NULL, 35, 0, 5),
(7, NULL, 60, 0, 8),
(8, NULL, 200, 0, 20),
(9, NULL, 95, 0, 10);

-- 8. COMPATIBILITY RULES
INSERT INTO `compatibility_rules` (`id`, `rule_name`, `source_category`, `target_category`, `source_attribute`, `target_attribute`, `operator`, `error_severity`, `message_en`, `message_ar`, `is_active`) VALUES
(1, 'CPU_Motherboard_Socket', 'processors-cpu', 'motherboards', 'socket', 'socket', 'equals', 'error', 'The CPU socket does not match the motherboard socket.', 'سوكيت المعالج لا يتوافق مع سوكيت اللوحة الأم.', 1),
(2, 'RAM_Motherboard_Type', 'memory-ram', 'motherboards', 'memory_type', 'memory_type', 'equals', 'error', 'RAM generation does not match motherboard memory standard (e.g. DDR4 vs DDR5).', 'جيل الرامات لا يتوافق مع معيار الذاكرة باللوحة الأم (مثلاً DDR4 مع DDR5).', 1),
(3, 'GPU_Case_Length_Clearance', 'graphics-cards-gpu', 'cases', 'length_mm', 'max_gpu_length_mm', 'lte', 'error', 'The graphics card length exceeds the maximum GPU clearance of the selected case.', 'طول كارت الشاشة يتجاوز الحد الأقصى المسموح به داخل الكيسة المختارة.', 1),
(4, 'PSU_Wattage_Headroom', 'power-supplies-psu', 'system_total', 'wattage', 'estimated_wattage', 'wattage_headroom', 'warning', 'Recommended PSU wattage should be at least 20% higher than estimated system power draw.', 'يُوصى بأن تكون قدرة الباور سبلاي أعلى بنسبة 20% على الأقل من الاستهلاك التقديري.', 1);

-- 9. COUPONS
INSERT INTO `coupons` (`id`, `code`, `type`, `value_piastres_or_percent`, `min_order_piastres`, `max_discount_piastres`, `valid_from`, `valid_until`, `is_active`) VALUES
(1, 'CAVEX10', 'percentage', 10, 500000, 150000, NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 30 DAY, 1),
(2, 'WELCOMEEGP', 'fixed_amount', 20000, 200000, NULL, NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 60 DAY, 1);

-- 10. SAVED RIG BUILDS
INSERT INTO `saved_builds` (`id`, `uuid`, `user_id`, `share_code`, `title`, `description`, `total_price_piastres`, `total_tdp_watts`, `recommended_psu_watts`, `is_compatible`, `compatibility_notes`, `created_at`, `updated_at`) VALUES
(1, UUID(), 3, 'CVX-RIG-ALPHA1', 'God Tier 4K Cyber Battlestation', 'Ryzen 7 7800X3D + RTX 4080 Super with Corsair 850W Gold headroom.', 10839900, 510, 750, 1, JSON_ARRAY(
    JSON_OBJECT('key', 'socket', 'status', 'pass', 'title', 'Socket Match: AM5', 'description', 'AMD Ryzen 7 7800X3D pinout natively supported by ASUS ROG X670E-E.'),
    JSON_OBJECT('key', 'ram', 'status', 'pass', 'title', 'Memory Generation: DDR5', 'description', 'Corsair DDR5 matches motherboard DDR5 architecture.'),
    JSON_OBJECT('key', 'gpu_clearance', 'status', 'pass', 'title', 'GPU Clearance & Space Verified', 'description', '357mm card length fits within 420mm chassis clearance.'),
    JSON_OBJECT('key', 'power', 'status', 'pass', 'title', 'Power Supply Reserve Cleared', 'description', '850W Gold PSU leaves healthy +340W headroom above 510W TDP.')
), NOW(), NOW());

INSERT INTO `saved_build_items` (`id`, `saved_build_id`, `product_id`, `slot_key`, `quantity`, `unit_price_piastres`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'cpu', 1, 2099900, NOW(), NOW()),
(2, 1, 3, 'motherboard', 1, 2650000, NOW(), NOW()),
(3, 1, 4, 'ram', 1, 720000, NOW(), NOW()),
(4, 1, 2, 'gpu', 1, 4999900, NOW(), NOW()),
(5, 1, 5, 'storage', 1, 890000, NOW(), NOW()),
(6, 1, 6, 'psu', 1, 840000, NOW(), NOW()),
(7, 1, 7, 'case', 1, 460000, NOW(), NOW());

-- 11. NOTIFICATIONS
INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `body`, `icon`, `action_url`, `read_at`, `created_at`, `updated_at`) VALUES
(1, 3, 'order_status', 'Order Confirmed', 'Your order CVX-20261130-1001 is confirmed and awaiting technician testing.', 'check_circle', '/orders/CVX-20261130-1001', NULL, NOW() - INTERVAL 2 HOUR, NOW()),
(2, 3, 'order_status', 'Rig Assembled & Testing', 'Your custom build CVX-20261130-1001 passed 100% thermal benchmarks.', 'precision_manufacturing', '/orders/CVX-20261130-1001', NULL, NOW() - INTERVAL 1 HOUR, NOW()),
(3, 3, 'promo', 'New GPU Drop Alert', 'ASUS ROG Strix RTX 4080 Super now available in flash clearance.', 'bolt', '/catalog', NOW() - INTERVAL 30 MINUTE, NOW() - INTERVAL 5 HOUR, NOW());

SET FOREIGN_KEY_CHECKS = 1;
