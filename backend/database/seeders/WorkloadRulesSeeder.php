<?php

namespace Database\Seeders;

use App\Modules\Suitability\Models\WorkloadProfile;
use App\Modules\Suitability\Models\WorkloadRequirement;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class WorkloadRulesSeeder extends Seeder
{
    public function run(): void
    {
        if (WorkloadProfile::query()->count() === 0) {
            $this->call(HardwareBaseSeeder::class);
        }

        $profiles = WorkloadProfile::query()->get()->keyBy('code');
        $rules = $this->definitions();
        $now = now();

        foreach ($rules as $code => $definition) {
            $profile = $profiles->get($code);
            if (! $profile) {
                continue;
            }

            $activeMetrics = array_keys($definition['weights']);

            DB::table('workload_metric_weights')
                ->where('workload_id', $profile->id)
                ->whereNotIn('metric_key', $activeMetrics)
                ->delete();

            foreach ($definition['weights'] as $metricKey => $weight) {
                DB::table('workload_metric_weights')->updateOrInsert(
                    [
                        'workload_id' => $profile->id,
                        'metric_key' => $metricKey,
                    ],
                    [
                        'weight' => $weight,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ]
                );
            }

            foreach ($definition['requirements'] as $req) {
                WorkloadRequirement::query()->updateOrCreate(
                    [
                        'workload_id' => $profile->id,
                        'requirement_key' => $req['requirement_key'],
                    ],
                    [
                        'min_value' => $req['min_value'],
                        'recommended_value' => $req['recommended_value'],
                        'ideal_value' => $req['ideal_value'],
                        'severity' => $req['severity'],
                        'explanation_en' => $req['explanation_en'],
                        'explanation_ar' => $req['explanation_ar'],
                    ]
                );
            }
        }
    }

    /**
     * @return array<string, array{
     *     weights: array<string, float>,
     *     requirements: array<int, array{
     *         requirement_key: string,
     *         min_value: float|null,
     *         recommended_value: float|null,
     *         ideal_value: float|null,
     *         severity: string,
     *         explanation_en: string,
     *         explanation_ar: string
     *     }>
     * }>
     */
    private function definitions(): array
    {
        return [
            'gaming_1080p' => [
                'weights' => [
                    'gpu_raster_1080' => 0.450,
                    'cpu_single' => 0.300,
                    'cpu_multi' => 0.120,
                    'storage_seq' => 0.080,
                    'vram_capacity' => 0.030,
                    'ram_capacity' => 0.020,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated graphics card is required for smooth 1080p gaming.',
                        'explanation_ar' => 'يتطلب اللعب بدقة 1080p وجود كرت شاشة منفصل لأداء سلس.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 4,
                        'recommended_value' => 8,
                        'ideal_value' => 12,
                        'severity' => 'major',
                        'explanation_en' => 'At least 4 GB VRAM is needed (8 GB recommended) for modern 1080p textures.',
                        'explanation_ar' => 'يلزم توفر 4 جيجابايت VRAM على الأقل (ويُفضل 8 جيجابايت) للألعاب الحديثة.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 8,
                        'recommended_value' => 16,
                        'ideal_value' => 32,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM is recommended for stutter-free 1080p gaming.',
                        'explanation_ar' => 'يوصى بذاكرة 16 جيجابايت لتشغيل الألعاب بدقة 1080p دون تقطيع.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'An SSD significantly reduces game loading times and asset streaming hitching.',
                        'explanation_ar' => 'قرص SSD يقلل أوقات تحميل الألعاب بشكل ملحوظ ويمنع التقطيع.',
                    ],
                ],
            ],

            'gaming_1440p' => [
                'weights' => [
                    'gpu_raster_1440' => 0.450,
                    'cpu_single' => 0.200,
                    'vram_capacity' => 0.150,
                    'cpu_multi' => 0.080,
                    'ram_capacity' => 0.070,
                    'storage_seq' => 0.050,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated GPU is required for 1440p gaming.',
                        'explanation_ar' => 'يتطلب اللعب بدقة 1440p كرت شاشة منفصل.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 8,
                        'recommended_value' => 12,
                        'ideal_value' => 16,
                        'severity' => 'major',
                        'explanation_en' => '8 GB VRAM minimum (12 GB recommended) is required for 1440p high-detail textures.',
                        'explanation_ar' => 'يتطلب اللعب بدقة 1440p ذاكرة كرت شاشة 8 جيجابايت على الأقل (12 جيجابايت موصى بها).',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 32,
                        'severity' => 'major',
                        'explanation_en' => 'At least 16 GB RAM is required for modern 1440p titles.',
                        'explanation_ar' => 'يلزم 16 جيجابايت من الذاكرة العشوائية على الأقل لألعاب 1440p الحديثة.',
                    ],
                    [
                        'requirement_key' => 'has_nvme_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'An NVMe SSD is recommended for DirectStorage and fast level loading.',
                        'explanation_ar' => 'يُفضل وجود قرص NVMe SSD لتحميل المراحل بسرعة.',
                    ],
                ],
            ],

            'gaming_4k' => [
                'weights' => [
                    'gpu_raster_4k' => 0.550,
                    'gpu_raytracing' => 0.150,
                    'cpu_single' => 0.150,
                    'vram_capacity' => 0.080,
                    'storage_seq' => 0.040,
                    'ram_capacity' => 0.030,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A high-end dedicated GPU is mandatory for 4K Ultra gaming.',
                        'explanation_ar' => 'كرت الشاشة المنفصل القوي ضروري جداً للألعاب بدقة 4K.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 10,
                        'recommended_value' => 16,
                        'ideal_value' => 24,
                        'severity' => 'blocker',
                        'explanation_en' => 'At least 10 GB VRAM is required for 4K textures and frame buffers.',
                        'explanation_ar' => 'يلزم توفر 10 جيجابايت VRAM على الأقل لدقة 4K.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '32 GB RAM is recommended for 4K gaming with background apps.',
                        'explanation_ar' => 'يوصى بـ 32 جيجابايت RAM للألعاب بدقة 4K.',
                    ],
                    [
                        'requirement_key' => 'has_nvme_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'NVMe storage prevents texture streaming bottlenecks at 4K.',
                        'explanation_ar' => 'تخزين NVMe يمنع تأخر تحميل الأنسجة بدقة 4K.',
                    ],
                ],
            ],

            'esports_high_fps' => [
                'weights' => [
                    'cpu_single' => 0.400,
                    'gpu_raster_1080' => 0.300,
                    'ram_bandwidth' => 0.150,
                    'ram_capacity' => 0.080,
                    'storage_random' => 0.070,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated GPU is required to sustain 144-240+ FPS in competitive titles.',
                        'explanation_ar' => 'يتطلب الوصول إلى 144-240+ إطاراً وجود كرت شاشة منفصل.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 6,
                        'recommended_value' => 8,
                        'ideal_value' => 8,
                        'severity' => 'major',
                        'explanation_en' => 'At least 6 CPU cores are recommended for consistent high-FPS frame times.',
                        'explanation_ar' => 'يوصى بـ 6 أنوية معالج على الأقل لاستقرار الإطارات العالية.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 16,
                        'ideal_value' => 32,
                        'severity' => 'major',
                        'explanation_en' => '16 GB dual-channel RAM helps maintain high 1% low frame rates.',
                        'explanation_ar' => 'ذاكرة 16 جيجابايت ثنائية القناة تحافظ على ثبات الإطارات.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'SSD storage ensures quick match loading and OS responsiveness.',
                        'explanation_ar' => 'قرص SSD يضمن سرعة تحميل المباريات واستجابة النظام.',
                    ],
                ],
            ],

            'video_editing_4k' => [
                'weights' => [
                    'cpu_multi' => 0.400,
                    'gpu_encode' => 0.250,
                    'storage_seq' => 0.150,
                    'ram_capacity' => 0.080,
                    'vram_capacity' => 0.070,
                    'cpu_single' => 0.050,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'blocker',
                        'explanation_en' => '4K video timelines require at least 16 GB RAM (32-64 GB recommended).',
                        'explanation_ar' => 'مونتاج الفيديو 4K يتطلب 16 جيجابايت RAM على الأقل (ويوصى بـ 32-64 جيجابايت).',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 6,
                        'recommended_value' => 8,
                        'ideal_value' => 16,
                        'severity' => 'major',
                        'explanation_en' => '6+ GB VRAM is needed for GPU-accelerated effects and color grading.',
                        'explanation_ar' => 'يلزم 6 جيجابايت VRAM أو أكثر لتسريع المؤثرات وتصحيح الألوان.',
                    ],
                    [
                        'requirement_key' => 'has_nvme_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'Fast NVMe SSD scratch storage is essential for smooth 4K playback.',
                        'explanation_ar' => 'قرص NVMe SSD السريع ضروري لتشغيل مقاطع 4K بسلاسة أثناء التحرير.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 6,
                        'recommended_value' => 12,
                        'ideal_value' => 16,
                        'severity' => 'minor',
                        'explanation_en' => 'More CPU cores speed up rendering and export times.',
                        'explanation_ar' => 'زيادة أنوية المعالج تسرّع عمليات التصدير والريندر.',
                    ],
                ],
            ],

            '3d_rendering_vfx' => [
                'weights' => [
                    'gpu_compute' => 0.300,
                    'cpu_multi' => 0.250,
                    'vram_capacity' => 0.200,
                    'ram_capacity' => 0.150,
                    'gpu_raytracing' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated GPU is required for 3D viewport rendering and GPU compute.',
                        'explanation_ar' => 'يلزم وجود كرت شاشة منفصل للتصميم ثلاثي الأبعاد والريندر.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 8,
                        'recommended_value' => 12,
                        'ideal_value' => 24,
                        'severity' => 'major',
                        'explanation_en' => '8+ GB VRAM is needed to hold complex 3D scenes and textures.',
                        'explanation_ar' => 'يلزم 8 جيجابايت VRAM على الأقل لتحميل المشاهد ثلاثية الأبعاد المعقدة.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '32 GB RAM is recommended for large scenes, simulations, and VFX caches.',
                        'explanation_ar' => 'يوصى بـ 32 جيجابايت RAM للمشاهد الكبيرة والمحاكاة البصرية.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'SSD storage accelerates project loading and texture caching.',
                        'explanation_ar' => 'قرص SSD يسرّع فتح المشاريع وتخزين الأنسجة المؤقتة.',
                    ],
                ],
            ],

            'cad_engineering' => [
                'weights' => [
                    'cpu_single' => 0.350,
                    'ram_capacity' => 0.250,
                    'gpu_compute' => 0.200,
                    'vram_capacity' => 0.100,
                    'storage_random' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'blocker',
                        'explanation_en' => 'CAD assemblies require at least 16 GB RAM.',
                        'explanation_ar' => 'برامج التصميم الهندسي CAD تتطلب 16 جيجابايت RAM على الأقل.',
                    ],
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'A dedicated GPU is strongly recommended for smooth 3D CAD viewports.',
                        'explanation_ar' => 'يوصى بشدة بكرت شاشة منفصل لعرض النماذج الهندسية بسلاسة.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'An SSD keeps large CAD assemblies responsive.',
                        'explanation_ar' => 'قرص SSD يحافظ على سرعة فتح الملفات الهندسية الكبيرة.',
                    ],
                ],
            ],

            'software_dev' => [
                'weights' => [
                    'cpu_multi' => 0.350,
                    'cpu_single' => 0.250,
                    'ram_capacity' => 0.250,
                    'storage_random' => 0.150,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM minimum (32 GB recommended) for IDEs, Docker, and databases.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل (32 جيجابايت موصى بها) لبيئات التطوير والحاويات.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'An SSD is essential for fast builds, indexing, and container I/O.',
                        'explanation_ar' => 'قرص SSD ضروري لسرعة بناء المشاريع وتشغيل الحاويات.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 4,
                        'recommended_value' => 8,
                        'ideal_value' => 16,
                        'severity' => 'minor',
                        'explanation_en' => '8+ cores significantly reduce compile and test suite times.',
                        'explanation_ar' => '8 أنوية أو أكثر تقلل وقت ترجمة الشيفرة وتشغيل الاختبارات.',
                    ],
                ],
            ],

            'ai_ml_local' => [
                'weights' => [
                    'vram_capacity' => 0.350,
                    'gpu_compute' => 0.350,
                    'ram_capacity' => 0.150,
                    'cpu_multi' => 0.080,
                    'storage_seq' => 0.070,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated GPU with substantial VRAM is required for local AI/ML inference.',
                        'explanation_ar' => 'يتطلب الذكاء الاصطناعي المحلي كرت شاشة منفصل بذاكرة VRAM كبيرة.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 8,
                        'recommended_value' => 16,
                        'ideal_value' => 24,
                        'severity' => 'blocker',
                        'explanation_en' => 'At least 8 GB VRAM (16-24 GB recommended) is required to load local models.',
                        'explanation_ar' => 'يلزم 8 جيجابايت VRAM على الأقل (16-24 جيجابايت موصى بها) لتحميل النماذج محلياً.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '32 GB system RAM is recommended for model weights offloading and datasets.',
                        'explanation_ar' => 'يوصى بـ 32 جيجابايت RAM لمعالجة البيانات وتحميل النماذج.',
                    ],
                    [
                        'requirement_key' => 'has_nvme_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'minor',
                        'explanation_en' => 'Fast NVMe storage speeds up loading multi-gigabyte model checkpoints.',
                        'explanation_ar' => 'قرص NVMe السريع يسرّع تحميل ملفات النماذج الضخمة.',
                    ],
                ],
            ],

            'streaming_content' => [
                'weights' => [
                    'gpu_encode' => 0.250,
                    'gpu_raster_1080' => 0.250,
                    'cpu_multi' => 0.250,
                    'ram_capacity' => 0.150,
                    'storage_seq' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated GPU with hardware video encoding is needed for gaming while streaming.',
                        'explanation_ar' => 'يلزم كرت شاشة منفصل بترميز فيديو مدمج للبث واللعب معاً.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 32,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM minimum (32 GB recommended) for OBS, game, and browser overlays.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل (32 موصى بها) لتشغيل OBS والألعاب معاً.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 6,
                        'recommended_value' => 8,
                        'ideal_value' => 12,
                        'severity' => 'minor',
                        'explanation_en' => '8+ CPU cores help handle scene compositing, audio filters, and chat tools.',
                        'explanation_ar' => '8 أنوية أو أكثر تساعد في إدارة البث والمؤثرات الصوتية بسلاسة.',
                    ],
                ],
            ],

            'office_productivity' => [
                'weights' => [
                    'cpu_single' => 0.350,
                    'ram_capacity' => 0.250,
                    'storage_random' => 0.250,
                    'cpu_efficiency' => 0.150,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'cpu_or_igpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A display output (integrated GPU or dedicated GPU) is required.',
                        'explanation_ar' => 'يلزم وجود مخرج شاشة عبر معالج رسومي مدمج أو كرت شاشة منفصل.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 8,
                        'recommended_value' => 16,
                        'ideal_value' => 16,
                        'severity' => 'major',
                        'explanation_en' => 'At least 8 GB RAM (16 GB recommended) for smooth browser and office multitasking.',
                        'explanation_ar' => 'يلزم 8 جيجابايت RAM على الأقل (16 جيجابايت موصى بها) لتعدد المهام المكتبية.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'An SSD is strongly recommended for snappy boot and application launch times.',
                        'explanation_ar' => 'يوصى بقرص SSD لإقلاع سريع وتشغيل فوري للبرامج.',
                    ],
                ],
            ],

            'graphic_design_photo' => [
                'weights' => [
                    'cpu_single' => 0.350,
                    'ram_capacity' => 0.250,
                    'gpu_compute' => 0.200,
                    'storage_seq' => 0.100,
                    'vram_capacity' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM minimum (32 GB recommended) for multi-layer Photoshop and RAW editing.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل (32 موصى بها) لتعديل الصور والطبقات المتعددة.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'An SSD is needed for fast Photoshop scratch disk and RAW catalog browsing.',
                        'explanation_ar' => 'قرص SSD ضروري لسرعة ملفات التخزين المؤقت وتصفح صور RAW.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 4,
                        'recommended_value' => 8,
                        'ideal_value' => 12,
                        'severity' => 'minor',
                        'explanation_en' => '4+ GB VRAM improves GPU-accelerated canvas zoom, blur, and AI filters.',
                        'explanation_ar' => 'ذاكرة 4 جيجابايت VRAM أو أكثر تحسن تسريع الفلاتر والذكاء الاصطناعي.',
                    ],
                ],
            ],

            'music_production_daw' => [
                'weights' => [
                    'cpu_single' => 0.350,
                    'cpu_multi' => 0.300,
                    'ram_capacity' => 0.200,
                    'storage_random' => 0.150,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM minimum (32 GB recommended) for sample libraries and VST instruments.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل (32 موصى بها) لمكتبات الصوت والإضافات.',
                    ],
                    [
                        'requirement_key' => 'has_nvme_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'Fast NVMe SSD storage prevents audio dropouts when streaming large sample libraries.',
                        'explanation_ar' => 'قرص NVMe SSD السريع يمنع تقطع الصوت أثناء تحميل العينات الصوتية.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 6,
                        'recommended_value' => 8,
                        'ideal_value' => 12,
                        'severity' => 'minor',
                        'explanation_en' => 'More cores allow higher track counts and real-time effects.',
                        'explanation_ar' => 'زيادة الأنوية تتيح تشغيل مسارات صوتية ومؤثرات أكثر في الوقت الفعلي.',
                    ],
                ],
            ],

            'data_science_analytics' => [
                'weights' => [
                    'ram_capacity' => 0.300,
                    'cpu_multi' => 0.300,
                    'gpu_compute' => 0.200,
                    'storage_seq' => 0.100,
                    'vram_capacity' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'blocker',
                        'explanation_en' => 'At least 16 GB RAM is required to manipulate large in-memory dataframes.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل لمعالجة مجموعات البيانات الكبيرة.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'SSD storage speeds up dataset ingestion and parquet/CSV parsing.',
                        'explanation_ar' => 'قرص SSD يسرّع قراءة ومعالجة ملفات البيانات الكبيرة.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 6,
                        'recommended_value' => 8,
                        'ideal_value' => 16,
                        'severity' => 'minor',
                        'explanation_en' => 'Multi-core CPUs accelerate parallel data pipelines and cross-validation.',
                        'explanation_ar' => 'المعالجات متعددة الأنوية تسرّع معالجة البيانات المتوازية.',
                    ],
                ],
            ],

            'virtualization_homelab' => [
                'weights' => [
                    'cpu_multi' => 0.350,
                    'ram_capacity' => 0.350,
                    'storage_random' => 0.150,
                    'storage_endurance' => 0.150,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 32,
                        'recommended_value' => 64,
                        'ideal_value' => 128,
                        'severity' => 'blocker',
                        'explanation_en' => 'Running multiple VMs requires at least 32 GB RAM (64 GB+ recommended).',
                        'explanation_ar' => 'تشغيل عدة أنظمة افتراضية يتطلب 32 جيجابايت RAM على الأقل.',
                    ],
                    [
                        'requirement_key' => 'cpu_cores',
                        'min_value' => 8,
                        'recommended_value' => 12,
                        'ideal_value' => 16,
                        'severity' => 'major',
                        'explanation_en' => '8+ CPU cores are recommended for allocating vCPUs across concurrent VMs.',
                        'explanation_ar' => 'يوصى بـ 8 أنوية معالج أو أكثر لتوزيع الموارد على الأنظمة الافتراضية.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'High-IOPS SSD storage prevents VM disk I/O contention.',
                        'explanation_ar' => 'قرص SSD عالي الأداء يمنع بطء الإدخال والإخراج بين الأنظمة الافتراضية.',
                    ],
                ],
            ],

            'vr_gaming' => [
                'weights' => [
                    'gpu_raster_1440' => 0.400,
                    'vram_capacity' => 0.200,
                    'cpu_single' => 0.200,
                    'ram_capacity' => 0.100,
                    'storage_seq' => 0.100,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'has_discrete_gpu',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'blocker',
                        'explanation_en' => 'A dedicated VR-ready GPU is required for dual-eye high-refresh rendering.',
                        'explanation_ar' => 'يتطلب الواقع الافتراضي كرت شاشة منفصل قوي لتشغيل النظارات بسلاسة.',
                    ],
                    [
                        'requirement_key' => 'vram_gb',
                        'min_value' => 8,
                        'recommended_value' => 12,
                        'ideal_value' => 16,
                        'severity' => 'major',
                        'explanation_en' => '8+ GB VRAM is needed to sustain high VR headset resolutions.',
                        'explanation_ar' => 'يلزم 8 جيجابايت VRAM أو أكثر لدقة نظارات الواقع الافتراضي.',
                    ],
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 32,
                        'severity' => 'major',
                        'explanation_en' => '16 GB RAM minimum is required for VR runtimes and games.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM على الأقل لتشغيل ألعاب الواقع الافتراضي.',
                    ],
                ],
            ],

            'trading_multi_monitor' => [
                'weights' => [
                    'cpu_single' => 0.300,
                    'ram_capacity' => 0.300,
                    'storage_random' => 0.200,
                    'cpu_multi' => 0.200,
                ],
                'requirements' => [
                    [
                        'requirement_key' => 'ram_gb',
                        'min_value' => 16,
                        'recommended_value' => 32,
                        'ideal_value' => 64,
                        'severity' => 'major',
                        'explanation_en' => '16+ GB RAM is needed for multiple live charting terminals and browser tabs.',
                        'explanation_ar' => 'يلزم 16 جيجابايت RAM أو أكثر لتشغيل منصات التداول والرسوم البيانية المتعددة.',
                    ],
                    [
                        'requirement_key' => 'has_ssd',
                        'min_value' => 1,
                        'recommended_value' => 1,
                        'ideal_value' => 1,
                        'severity' => 'major',
                        'explanation_en' => 'An SSD ensures instant platform responsiveness during market volatility.',
                        'explanation_ar' => 'قرص SSD يضمن استجابة فورية لمنصات التداول.',
                    ],
                    [
                        'requirement_key' => 'gpu_max_displays',
                        'min_value' => 3,
                        'recommended_value' => 4,
                        'ideal_value' => 4,
                        'severity' => 'minor',
                        'explanation_en' => 'Multi-monitor trading setups benefit from a GPU supporting 3-4+ displays.',
                        'explanation_ar' => 'تستفيد منصات التداول متعددة الشاشات من كرت يدعم 3-4 شاشات فأكثر.',
                    ],
                ],
            ],
        ];
    }
}
