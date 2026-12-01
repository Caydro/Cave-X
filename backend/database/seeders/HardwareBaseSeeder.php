<?php

namespace Database\Seeders;

use App\Modules\HardwareCatalog\Models\ComponentType;
use App\Modules\HardwareCatalog\Models\DataSource;
use App\Modules\HardwareCatalog\Models\Manufacturer;
use App\Modules\Scoring\Models\ArchitectureFactor;
use App\Modules\Suitability\Models\WorkloadProfile;
use Illuminate\Database\Seeder;

class HardwareBaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->seedComponentTypes();
        $this->seedManufacturers();
        $this->seedDataSources();
        $this->seedArchitectureFactors();
        $this->seedWorkloadProfiles();
    }

    private function seedComponentTypes(): void
    {
        $types = [
            ['code' => 'cpu', 'name_en' => 'Processor (CPU)', 'name_ar' => 'المعالج'],
            ['code' => 'gpu', 'name_en' => 'Graphics Card (GPU)', 'name_ar' => 'كرت الشاشة'],
            ['code' => 'motherboard', 'name_en' => 'Motherboard', 'name_ar' => 'اللوحة الأم'],
            ['code' => 'ram', 'name_en' => 'Memory (RAM)', 'name_ar' => 'الذاكرة العشوائية'],
            ['code' => 'storage', 'name_en' => 'Storage (SSD/HDD)', 'name_ar' => 'وحدة التخزين'],
            ['code' => 'psu', 'name_en' => 'Power Supply (PSU)', 'name_ar' => 'مزود الطاقة'],
            ['code' => 'case', 'name_en' => 'PC Case', 'name_ar' => 'صندوق الحاسب'],
            ['code' => 'cooler', 'name_en' => 'CPU Cooler', 'name_ar' => 'مبرد المعالج'],
            ['code' => 'monitor', 'name_en' => 'Monitor', 'name_ar' => 'الشاشة'],
            ['code' => 'laptop', 'name_en' => 'Laptop', 'name_ar' => 'لابتوب'],
            ['code' => 'prebuilt', 'name_en' => 'Prebuilt PC', 'name_ar' => 'جهاز تجميع جاهز'],
        ];

        foreach ($types as $type) {
            ComponentType::updateOrCreate(
                ['code' => $type['code']],
                ['name_en' => $type['name_en'], 'name_ar' => $type['name_ar']]
            );
        }
    }

    private function seedManufacturers(): void
    {
        $manufacturers = [
            ['name' => 'Intel', 'slug' => 'intel', 'website' => 'https://www.intel.com'],
            ['name' => 'AMD', 'slug' => 'amd', 'website' => 'https://www.amd.com'],
            ['name' => 'NVIDIA', 'slug' => 'nvidia', 'website' => 'https://www.nvidia.com'],
            ['name' => 'ASUS', 'slug' => 'asus', 'website' => 'https://www.asus.com'],
            ['name' => 'MSI', 'slug' => 'msi', 'website' => 'https://www.msi.com'],
            ['name' => 'Gigabyte', 'slug' => 'gigabyte', 'website' => 'https://www.gigabyte.com'],
            ['name' => 'Corsair', 'slug' => 'corsair', 'website' => 'https://www.corsair.com'],
            ['name' => 'Kingston', 'slug' => 'kingston', 'website' => 'https://www.kingston.com'],
            ['name' => 'Samsung', 'slug' => 'samsung', 'website' => 'https://www.samsung.com'],
            ['name' => 'Seasonic', 'slug' => 'seasonic', 'website' => 'https://seasonic.com'],
            ['name' => 'NZXT', 'slug' => 'nzxt', 'website' => 'https://nzxt.com'],
            ['name' => 'Noctua', 'slug' => 'noctua', 'website' => 'https://noctua.at'],
            ['name' => 'Western Digital', 'slug' => 'western-digital', 'website' => 'https://www.westerndigital.com'],
            ['name' => 'Crucial', 'slug' => 'crucial', 'website' => 'https://www.crucial.com'],
        ];

        foreach ($manufacturers as $manufacturer) {
            Manufacturer::updateOrCreate(
                ['slug' => $manufacturer['slug']],
                [
                    'name' => $manufacturer['name'],
                    'website' => $manufacturer['website'],
                ]
            );
        }
    }

    private function seedDataSources(): void
    {
        $sources = [
            [
                'name' => 'Manufacturer Official Specs',
                'type' => 'manufacturer',
                'license_note' => 'Official manufacturer datasheets and ARK/product specifications.',
                'url' => null,
            ],
            [
                'name' => 'Cave X Internal Lab',
                'type' => 'internal_benchmark',
                'license_note' => 'Cave X internal hardware verification and normalized benchmark suite.',
                'url' => null,
            ],
        ];

        foreach ($sources as $source) {
            DataSource::updateOrCreate(
                ['name' => $source['name']],
                [
                    'type' => $source['type'],
                    'license_note' => $source['license_note'],
                    'url' => $source['url'],
                ]
            );
        }
    }

    private function seedArchitectureFactors(): void
    {
        $factors = [
            // CPU Architectures (2015–present)
            ['type_code' => 'cpu', 'architecture' => 'Skylake', 'ipc_or_efficiency_factor' => 1.000, 'notes' => 'Intel 6th Gen (2015) baseline'],
            ['type_code' => 'cpu', 'architecture' => 'Excavator', 'ipc_or_efficiency_factor' => 0.720, 'notes' => 'AMD Bulldozer-family final revision (2015)'],
            ['type_code' => 'cpu', 'architecture' => 'Kaby Lake', 'ipc_or_efficiency_factor' => 1.010, 'notes' => 'Intel 7th Gen (2017)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen', 'ipc_or_efficiency_factor' => 1.000, 'notes' => 'AMD Ryzen 1000 (2017)'],
            ['type_code' => 'cpu', 'architecture' => 'Coffee Lake', 'ipc_or_efficiency_factor' => 1.020, 'notes' => 'Intel 8th/9th Gen (2017–2018)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen+', 'ipc_or_efficiency_factor' => 1.030, 'notes' => 'AMD Ryzen 2000 (2018)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen 2', 'ipc_or_efficiency_factor' => 1.180, 'notes' => 'AMD Ryzen 3000 (2019)'],
            ['type_code' => 'cpu', 'architecture' => 'Comet Lake', 'ipc_or_efficiency_factor' => 1.040, 'notes' => 'Intel 10th Gen (2020)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen 3', 'ipc_or_efficiency_factor' => 1.360, 'notes' => 'AMD Ryzen 5000 (2020)'],
            ['type_code' => 'cpu', 'architecture' => 'Apple M1', 'ipc_or_efficiency_factor' => 1.420, 'notes' => 'Apple Silicon M1 (2020)'],
            ['type_code' => 'cpu', 'architecture' => 'Rocket Lake', 'ipc_or_efficiency_factor' => 1.180, 'notes' => 'Intel 11th Gen (2021)'],
            ['type_code' => 'cpu', 'architecture' => 'Alder Lake', 'ipc_or_efficiency_factor' => 1.320, 'notes' => 'Intel 12th Gen hybrid P/E-core (2021)'],
            ['type_code' => 'cpu', 'architecture' => 'Raptor Lake', 'ipc_or_efficiency_factor' => 1.380, 'notes' => 'Intel 13th Gen (2022)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen 4', 'ipc_or_efficiency_factor' => 1.520, 'notes' => 'AMD Ryzen 7000 (2022)'],
            ['type_code' => 'cpu', 'architecture' => 'Apple M2', 'ipc_or_efficiency_factor' => 1.520, 'notes' => 'Apple Silicon M2 (2022)'],
            ['type_code' => 'cpu', 'architecture' => 'Raptor Lake Refresh', 'ipc_or_efficiency_factor' => 1.400, 'notes' => 'Intel 14th Gen (2023)'],
            ['type_code' => 'cpu', 'architecture' => 'Meteor Lake', 'ipc_or_efficiency_factor' => 1.350, 'notes' => 'Intel Core Ultra Series 1 mobile (2023)'],
            ['type_code' => 'cpu', 'architecture' => 'Apple M3', 'ipc_or_efficiency_factor' => 1.650, 'notes' => 'Apple Silicon M3 (2023)'],
            ['type_code' => 'cpu', 'architecture' => 'Zen 5', 'ipc_or_efficiency_factor' => 1.720, 'notes' => 'AMD Ryzen 9000 (2024)'],
            ['type_code' => 'cpu', 'architecture' => 'Arrow Lake', 'ipc_or_efficiency_factor' => 1.480, 'notes' => 'Intel Core Ultra Series 2 desktop (2024)'],
            ['type_code' => 'cpu', 'architecture' => 'Lunar Lake', 'ipc_or_efficiency_factor' => 1.450, 'notes' => 'Intel Core Ultra Series 2 mobile (2024)'],
            ['type_code' => 'cpu', 'architecture' => 'Apple M4', 'ipc_or_efficiency_factor' => 1.850, 'notes' => 'Apple Silicon M4 (2024)'],

            // GPU Architectures (2015–present)
            ['type_code' => 'gpu', 'architecture' => 'Maxwell', 'ipc_or_efficiency_factor' => 0.850, 'notes' => 'NVIDIA GTX 900 series (2014–2015)'],
            ['type_code' => 'gpu', 'architecture' => 'GCN 3', 'ipc_or_efficiency_factor' => 0.820, 'notes' => 'AMD Radeon R9 300/Fury (2015)'],
            ['type_code' => 'gpu', 'architecture' => 'Pascal', 'ipc_or_efficiency_factor' => 1.000, 'notes' => 'NVIDIA GTX 10 series (2016) baseline'],
            ['type_code' => 'gpu', 'architecture' => 'Polaris', 'ipc_or_efficiency_factor' => 0.920, 'notes' => 'AMD Radeon RX 400/500 (2016–2017)'],
            ['type_code' => 'gpu', 'architecture' => 'Vega', 'ipc_or_efficiency_factor' => 1.020, 'notes' => 'AMD Radeon RX Vega (2017)'],
            ['type_code' => 'gpu', 'architecture' => 'Turing', 'ipc_or_efficiency_factor' => 1.180, 'notes' => 'NVIDIA RTX 20 / GTX 16 series (2018)'],
            ['type_code' => 'gpu', 'architecture' => 'RDNA', 'ipc_or_efficiency_factor' => 1.160, 'notes' => 'AMD Radeon RX 5000 (2019)'],
            ['type_code' => 'gpu', 'architecture' => 'Ampere', 'ipc_or_efficiency_factor' => 1.380, 'notes' => 'NVIDIA RTX 30 series (2020)'],
            ['type_code' => 'gpu', 'architecture' => 'RDNA 2', 'ipc_or_efficiency_factor' => 1.350, 'notes' => 'AMD Radeon RX 6000 (2020)'],
            ['type_code' => 'gpu', 'architecture' => 'Ada Lovelace', 'ipc_or_efficiency_factor' => 1.620, 'notes' => 'NVIDIA RTX 40 series (2022)'],
            ['type_code' => 'gpu', 'architecture' => 'RDNA 3', 'ipc_or_efficiency_factor' => 1.540, 'notes' => 'AMD Radeon RX 7000 (2022)'],
            ['type_code' => 'gpu', 'architecture' => 'Arc Alchemist', 'ipc_or_efficiency_factor' => 1.250, 'notes' => 'Intel Arc A-series (2022)'],
            ['type_code' => 'gpu', 'architecture' => 'Arc Battlemage', 'ipc_or_efficiency_factor' => 1.450, 'notes' => 'Intel Arc B-series (2024)'],
            ['type_code' => 'gpu', 'architecture' => 'Blackwell', 'ipc_or_efficiency_factor' => 1.850, 'notes' => 'NVIDIA RTX 50 series (2025)'],
            ['type_code' => 'gpu', 'architecture' => 'RDNA 4', 'ipc_or_efficiency_factor' => 1.740, 'notes' => 'AMD Radeon RX 9000 (2025)'],
        ];

        foreach ($factors as $factor) {
            ArchitectureFactor::updateOrCreate(
                [
                    'type_code' => $factor['type_code'],
                    'architecture' => $factor['architecture'],
                ],
                [
                    'ipc_or_efficiency_factor' => $factor['ipc_or_efficiency_factor'],
                    'notes' => $factor['notes'],
                ]
            );
        }
    }

    private function seedWorkloadProfiles(): void
    {
        $profiles = [
            // 12 Core MVP Workloads
            [
                'code' => 'gaming_1080p',
                'name_en' => '1080p Gaming',
                'name_ar' => 'ألعاب بدقة 1080p',
                'description_en' => 'Smooth Full HD gaming at high settings and 60+ FPS.',
                'description_ar' => 'تشغيل الألعاب بسلاسة على دقة Full HD وإعدادات عالية.',
                'icon' => 'gamepad',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'gaming_1440p',
                'name_en' => '1440p Gaming',
                'name_ar' => 'ألعاب بدقة 1440p',
                'description_en' => 'High-refresh QHD gaming requiring balanced CPU and GPU.',
                'description_ar' => 'ألعاب بدقة QHD ومعدلات تحديث عالية بتوازن بين المعالج وكرت الشاشة.',
                'icon' => 'monitor',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'gaming_4k',
                'name_en' => '4K Ultra Gaming',
                'name_ar' => 'ألعاب بدقة 4K فائقة',
                'description_en' => 'GPU-bound 4K gaming with ray tracing and high VRAM demand.',
                'description_ar' => 'ألعاب بدقة 4K مع تتبع الأشعة واستهلاك مرتفع لذاكرة كرت الشاشة.',
                'icon' => 'tv',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'esports_high_fps',
                'name_en' => 'Competitive Esports (High FPS)',
                'name_ar' => 'الرياضات الإلكترونية (إطارات عالية)',
                'description_en' => 'CPU single-core focused builds targeting 240+ FPS.',
                'description_ar' => 'تجميعات تركز على الأداء الأحادي للمعالج للوصول إلى 240+ إطار.',
                'icon' => 'zap',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'video_editing_4k',
                'name_en' => '4K Video Editing & Color Grading',
                'name_ar' => 'مونتاج الفيديو 4K وتصحيح الألوان',
                'description_en' => 'Multi-core timeline scrubbing, hardware encoding, and fast NVMe scratch.',
                'description_ar' => 'تحرير فيديو 4K بسلاسة مع تسريع الترميز وتخزين NVMe سريع.',
                'icon' => 'film',
                'is_core_mvp' => true,
            ],
            [
                'code' => '3d_rendering_vfx',
                'name_en' => '3D Rendering & VFX',
                'name_ar' => 'التصميم ثلاثي الأبعاد والمؤثرات البصرية',
                'description_en' => 'GPU/CPU rendering in Blender, Cinema 4D, and Unreal Engine.',
                'description_ar' => 'الريندر والمؤثرات البصرية في برامج Blender وUnreal Engine.',
                'icon' => 'box',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'cad_engineering',
                'name_en' => 'CAD & Engineering Simulation',
                'name_ar' => 'التصميم الهندسي والمحاكاة (CAD)',
                'description_en' => 'AutoCAD, SolidWorks, and architectural modeling workloads.',
                'description_ar' => 'برامج التصميم الهندسي مثل AutoCAD وSolidWorks والمحاكاة.',
                'icon' => 'compass',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'software_dev',
                'name_en' => 'Software Development & Containers',
                'name_ar' => 'تطوير البرمجيات والحاويات',
                'description_en' => 'Fast compilation, Docker containers, IDEs, and local databases.',
                'description_ar' => 'ترجمة الشيفرة البرمجية بسرعة وتشغيل الحاويات وبيئات التطوير.',
                'icon' => 'code',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'ai_ml_local',
                'name_en' => 'Local AI & Machine Learning',
                'name_ar' => 'الذكاء الاصطناعي المحلي وتعلم الآلة',
                'description_en' => 'High-VRAM GPU workloads for local LLMs, Stable Diffusion, and PyTorch.',
                'description_ar' => 'تشغيل النماذج اللغوية وتوليد الصور وتعلم الآلة محلياً.',
                'icon' => 'cpu',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'streaming_content',
                'name_en' => 'Live Streaming & Content Creation',
                'name_ar' => 'البث المباشر وصناعة المحتوى',
                'description_en' => 'Simultaneous gaming and hardware-accelerated NVENC/AV1 streaming.',
                'description_ar' => 'اللعب والبث المباشر في وقت واحد باستخدام ترميز الفيديو المدمج.',
                'icon' => 'video',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'office_productivity',
                'name_en' => 'Office & Everyday Productivity',
                'name_ar' => 'الأعمال المكتبية والإنتاجية اليومية',
                'description_en' => 'Web browsing, spreadsheets, video calls, and multitasking.',
                'description_ar' => 'تصفح الإنترنت والجداول الحسابية والاجتماعات وتعدد المهام.',
                'icon' => 'briefcase',
                'is_core_mvp' => true,
            ],
            [
                'code' => 'graphic_design_photo',
                'name_en' => 'Graphic Design & Photo Editing',
                'name_ar' => 'التصميم الجرافيكي وتعديل الصور',
                'description_en' => 'Adobe Photoshop, Illustrator, and color-accurate workflows.',
                'description_ar' => 'التصميم الاحترافي وتعديل الصور على Photoshop وIllustrator.',
                'icon' => 'image',
                'is_core_mvp' => true,
            ],

            // 5 Extended Workloads
            [
                'code' => 'music_production_daw',
                'name_en' => 'Music Production & DAW',
                'name_ar' => 'الإنتاج الموسيقي والهندسة الصوتية',
                'description_en' => 'Low-latency audio processing, VST plugins, and multi-track mixing.',
                'description_ar' => 'معالجة الصوت بزمن استجابة منخفض وتشغيل الإضافات الصوتية.',
                'icon' => 'music',
                'is_core_mvp' => false,
            ],
            [
                'code' => 'data_science_analytics',
                'name_en' => 'Data Science & Analytics',
                'name_ar' => 'علم البيانات وتحليل البيانات',
                'description_en' => 'Large in-memory datasets, Python/R pipelines, and statistical modeling.',
                'description_ar' => 'معالجة مجموعات البيانات الضخمة والنمذجة الإحصائية.',
                'icon' => 'bar-chart',
                'is_core_mvp' => false,
            ],
            [
                'code' => 'virtualization_homelab',
                'name_en' => 'Virtualization & Home Lab',
                'name_ar' => 'المحاكاة الافتراضية والخوادم المنزلية',
                'description_en' => 'Running multiple VMs, Proxmox/Hyper-V, and high-RAM workloads.',
                'description_ar' => 'تشغيل عدة أنظمة افتراضية مع استهلاك مرتفع للأنوية والذاكرة.',
                'icon' => 'server',
                'is_core_mvp' => false,
            ],
            [
                'code' => 'vr_gaming',
                'name_en' => 'Virtual Reality (VR) Gaming',
                'name_ar' => 'ألعاب الواقع الافتراضي (VR)',
                'description_en' => 'Dual-eye high-resolution rendering with consistent frame times.',
                'description_ar' => 'تشغيل نظارات الواقع الافتراضي بدقة عالية وإطارات مستقرة.',
                'icon' => 'eye',
                'is_core_mvp' => false,
            ],
            [
                'code' => 'trading_multi_monitor',
                'name_en' => 'Financial Trading & Multi-Monitor',
                'name_ar' => 'التداول المالي وتعدد الشاشات',
                'description_en' => 'Multi-display output, real-time charting, and reliable uptime.',
                'description_ar' => 'دعم تعدد الشاشات وبرامج الرسوم البيانية المباشرة.',
                'icon' => 'trending-up',
                'is_core_mvp' => false,
            ],
        ];

        foreach ($profiles as $profile) {
            WorkloadProfile::updateOrCreate(
                ['code' => $profile['code']],
                [
                    'name_en' => $profile['name_en'],
                    'name_ar' => $profile['name_ar'],
                    'description_en' => $profile['description_en'],
                    'description_ar' => $profile['description_ar'],
                    'icon' => $profile['icon'],
                    'is_core_mvp' => $profile['is_core_mvp'],
                    'is_active' => true,
                    'ruleset_version' => 1,
                ]
            );
        }
    }
}
