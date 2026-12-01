<!DOCTYPE html>
<html lang="{{ $locale }}" dir="{{ $isRtl ? 'rtl' : 'ltr' }}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CaveX — {{ $isRtl ? 'تقرير تقييم التجميعة' : 'Hardware Suitability Report' }} ({{ $build->name }})</title>
    <style>
        :root {
            --bg: #0b0f17;
            --surface: #121826;
            --border: #232d42;
            --text: #e5e7eb;
            --muted: #9ca3af;
            --accent: #38bdf8;
            --good: #22c55e;
            --warn: #f59e0b;
            --bad: #ef4444;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            padding: 24px;
            font-family: 'Segoe UI', Tahoma, Arial, sans-serif;
            background: #f8fafc;
            color: #0f172a;
            line-height: 1.5;
        }
        .sheet {
            max-width: 960px;
            margin: 0 auto;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 32px;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #0f172a;
            padding-bottom: 16px;
            margin-bottom: 24px;
        }
        .brand {
            font-size: 24px;
            font-weight: 800;
            letter-spacing: 0.04em;
            color: #0f172a;
        }
        .brand span { color: #0284c7; }
        .meta { font-size: 12px; color: #475569; text-align: {{ $isRtl ? 'left' : 'right' }}; }
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 12px;
            margin-bottom: 24px;
        }
        .card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 12px 14px;
        }
        .card-label { font-size: 11px; text-transform: uppercase; color: #64748b; }
        .card-value { font-size: 20px; font-weight: 700; color: #0f172a; margin-top: 4px; }
        h2 {
            font-size: 16px;
            margin: 24px 0 10px;
            padding-bottom: 6px;
            border-bottom: 1px solid #e2e8f0;
            color: #0f172a;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            margin-bottom: 16px;
        }
        th, td {
            padding: 8px 10px;
            border-bottom: 1px solid #e2e8f0;
            text-align: {{ $isRtl ? 'right' : 'left' }};
        }
        th { background: #f1f5f9; font-weight: 600; color: #334155; }
        .badge {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 9999px;
            font-size: 11px;
            font-weight: 600;
        }
        .badge-pass { background: #dcfce7; color: #166534; }
        .badge-marginal { background: #fef3c7; color: #92400e; }
        .badge-fail { background: #fee2e2; color: #991b1b; }
        .disclaimer {
            margin-top: 24px;
            padding-top: 12px;
            border-top: 1px dashed #cbd5e1;
            font-size: 11px;
            color: #64748b;
        }
        @media print {
            body { background: #ffffff; padding: 0; }
            .sheet { border: none; border-radius: 0; padding: 12px; }
        }
    </style>
</head>
<body>
<div class="sheet">
    <div class="header">
        <div>
            <div class="brand">CAVE<span>X</span></div>
            <div style="font-size: 14px; color: #334155; margin-top: 2px;">
                {{ $isRtl ? 'تقرير التوافق والأداء الهندسي' : 'Hardware Suitability & Compatibility Report' }}
            </div>
        </div>
        <div class="meta">
            <div><strong>{{ $build->name }}</strong></div>
            <div>{{ $isRtl ? 'رمز المشاركة:' : 'Share Token:' }} {{ $build->share_token }}</div>
            <div>{{ $report['meta']['generated_at'] ?? '' }}</div>
        </div>
    </div>

    <div class="summary-grid">
        <div class="card">
            <div class="card-label">{{ $isRtl ? 'التقييم العام' : 'Overall Score' }}</div>
            <div class="card-value">{{ $report['summary']['overall_score'] ?? 0 }} / 100</div>
        </div>
        <div class="card">
            <div class="card-label">{{ $isRtl ? 'الحكم' : 'Verdict' }}</div>
            <div class="card-value">{{ $report['summary']['verdict'] ?? 'N/A' }}</div>
        </div>
        <div class="card">
            <div class="card-label">{{ $isRtl ? 'التوافق' : 'Compatibility' }}</div>
            <div class="card-value">{{ ($report['summary']['is_compatible'] ?? false) ? ($isRtl ? 'متوافق' : 'Compatible') : ($isRtl ? 'تحذيرات' : 'Issues') }}</div>
        </div>
        <div class="card">
            <div class="card-label">{{ $isRtl ? 'الطاقة المقدرة' : 'Est. Wattage' }}</div>
            <div class="card-value">{{ $report['power']['estimated_wattage'] ?? 0 }} W</div>
        </div>
    </div>

    @if(!empty($report['laptop_extras']))
        <h2>{{ $isRtl ? 'مؤشرات اللابتوب المتنقلة' : 'Laptop Mobility & Thermals' }}</h2>
        <div class="summary-grid">
            <div class="card">
                <div class="card-label">{{ $isRtl ? 'البطارية المقدرة' : 'Battery Est.' }}</div>
                <div class="card-value">{{ $report['laptop_extras']['battery_est']['hours'] ?? '-' }}h</div>
            </div>
            <div class="card">
                <div class="card-label">{{ $isRtl ? 'سهولة الحمل' : 'Portability' }}</div>
                <div class="card-value">{{ $report['laptop_extras']['portability']['score'] ?? '-' }}</div>
            </div>
            <div class="card">
                <div class="card-label">{{ $isRtl ? 'التبريد' : 'Thermals' }}</div>
                <div class="card-value">{{ $report['laptop_extras']['thermals']['score'] ?? '-' }}</div>
            </div>
            <div class="card">
                <div class="card-label">{{ $isRtl ? 'الشاشة' : 'Display' }}</div>
                <div class="card-value">{{ $report['laptop_extras']['display_notes']['score'] ?? '-' }}</div>
            </div>
        </div>
        <p style="font-size: 13px; color: #475569;">{{ $report['laptop_extras']['display_notes']['summary'] ?? '' }}</p>
    @endif

    <h2>{{ $isRtl ? 'المكونات' : 'Components' }}</h2>
    <table>
        <thead>
        <tr>
            <th>{{ $isRtl ? 'النوع' : 'Type' }}</th>
            <th>{{ $isRtl ? 'المكون' : 'Component' }}</th>
            <th>{{ $isRtl ? 'الشركة' : 'Manufacturer' }}</th>
            <th>{{ $isRtl ? 'السنة' : 'Year' }}</th>
        </tr>
        </thead>
        <tbody>
        @foreach($report['components'] ?? [] as $comp)
            <tr>
                <td>{{ strtoupper((string) ($comp['type_code'] ?? '')) }}</td>
                <td>{{ $comp['display_name'] ?? '' }}</td>
                <td>{{ $comp['manufacturer'] ?? '-' }}</td>
                <td>{{ $comp['release_year'] ?? '-' }}</td>
            </tr>
        @endforeach
        </tbody>
    </table>

    <h2>{{ $isRtl ? 'تقييم أحمال العمل' : 'Workload Suitability' }}</h2>
    <table>
        <thead>
        <tr>
            <th>{{ $isRtl ? 'الاستخدام' : 'Workload' }}</th>
            <th>{{ $isRtl ? 'الدرجة' : 'Score' }}</th>
            <th>{{ $isRtl ? 'الحكم' : 'Verdict' }}</th>
        </tr>
        </thead>
        <tbody>
        @foreach($report['workloads'] ?? [] as $wl)
            <tr>
                <td>{{ $wl['name'] ?? $wl['workload_code'] }}</td>
                <td>{{ $wl['score'] ?? 0 }}</td>
                <td>{{ $wl['verdict'] ?? '' }}</td>
            </tr>
        @endforeach
        </tbody>
    </table>

    @if(!empty($report['software_checks']['items']))
        <h2>{{ $isRtl ? 'توافق البرامج والألعاب (Can I Run It?)' : 'Software & Game Compatibility' }}</h2>
        <table>
            <thead>
            <tr>
                <th>{{ $isRtl ? 'البرنامج / اللعبة' : 'Title' }}</th>
                <th>{{ $isRtl ? 'النوع' : 'Kind' }}</th>
                <th>{{ $isRtl ? 'أعلى مستوى متاح' : 'Best Tier' }}</th>
                <th>{{ $isRtl ? 'النتيجة' : 'Verdict' }}</th>
            </tr>
            </thead>
            <tbody>
            @foreach($report['software_checks']['items'] as $sw)
                @php
                    $v = $sw['verdict'] ?? 'fail';
                    $badgeClass = $v === 'pass' ? 'badge-pass' : ($v === 'marginal' ? 'badge-marginal' : 'badge-fail');
                @endphp
                <tr>
                    <td>{{ $sw['name'] }}</td>
                    <td>{{ strtoupper((string) $sw['kind']) }}</td>
                    <td>{{ $sw['best_playable_tier'] ?? '-' }}</td>
                    <td><span class="badge {{ $badgeClass }}">{{ strtoupper($v) }}</span></td>
                </tr>
            @endforeach
            </tbody>
        </table>
    @endif

    <div class="disclaimer">
        @foreach($report['disclaimers'] ?? [] as $line)
            <div>• {{ $line }}</div>
        @endforeach
    </div>
</div>
</body>
</html>
