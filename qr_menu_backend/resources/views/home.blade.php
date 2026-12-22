<!DOCTYPE html>
<html lang="ckb" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cafe</title>
    @include('partials.theme')
    <style>
        body { text-align: center; padding: 40px 16px; } h1 { color: var(--green); } .logo { color: var(--green); }
        .qr svg { background: white; border-radius: 24px; padding: 14px; max-width: 100%; }
        code { direction: ltr; display: inline-block; background: var(--card); padding: 6px 16px; border-radius: 99px; font-size: 18px; }
    </style>
</head>
<body>
    @include('partials.logo', ['size' => 72])
    <h1>سێرڤەرەکە ئیش دەکات</h1>
    @if($qrCode)
        <p>بە مۆبایل ئەم QR ـە سکان بکە. ئەگەر هەمان لاپەڕە کرایەوە، پەیوەندییەکە دروستە.</p>
        <div class="qr">{!! $qrCode !!}</div>
        <p><code>{{ $url }}</code></p>
        <p>مۆبایلەکە دەبێت لەسەر هەمان WiFi بێت.</p>
    @endif
</body>
</html>
