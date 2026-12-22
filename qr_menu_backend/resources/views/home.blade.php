<!DOCTYPE html>
<html lang="ckb" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ config('app.name') }}</title>
    @include('partials.theme')
    <style>
        body { text-align: center; padding: 32px 16px; max-width: 1100px; margin: 0 auto; }
        h1 { color: var(--green); margin: 4px 0; } .logo { color: var(--green); }
        .tables { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 18px; margin-top: 26px; }
        .table { background: var(--card); border-radius: 26px; padding: 18px; box-shadow: 0 6px 18px rgba(31,61,46,.08); }
        .table svg { width: 100%; height: auto; max-width: 200px; } .table h2 { margin: 6px 0 12px; color: var(--green); }
        .table a { display: inline-block; border-radius: 99px; padding: 8px 18px; font-weight: 700; text-decoration: none; background: var(--sand); color: var(--green); }
        .table a.main { background: var(--green); color: #fff; }
    </style>
</head>
<body>
    @include('partials.logo', ['size' => 64])
    @if($isServer)
        <h1>QR ـی مێزەکان</h1>
        <p>بە مۆبایل QR ـی مێزێک سکان بکە بۆ بینینی مینیو و ناردنی داواکاری. مۆبایلەکە دەبێت لەسەر هەمان WiFi بێت.</p>
        <div class="tables">
            @foreach($tables as $table)
                <div class="table">
                    {!! $table['qr'] !!}
                    <h2>مێزی {{ $table['number'] }}</h2>
                    <a class="main" href="{{ $table['menu'] }}" target="_blank">مینیو</a>
                    <a href="{{ $table['print'] }}" target="_blank">چاپکردن</a>
                </div>
            @endforeach
        </div>
    @else
        <h1>پەیوەندییەکە دروستە ✓</h1>
        <p>بۆ بینینی مینیو و داواکردن، QR ـی سەر مێزەکەت سکان بکە.</p>
    @endif
</body>
</html>
