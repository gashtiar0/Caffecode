<!DOCTYPE html>
<html lang="ckb" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cafe</title>
    <style>
        body { font-family: Tahoma, sans-serif; background: #F7F3EB; color: #4E342E; text-align: center; padding: 30px 15px; line-height: 1.8; }
        .qr svg { background: white; border-radius: 15px; padding: 10px; }
        code { direction: ltr; display: inline-block; background: white; padding: 4px 12px; border-radius: 8px; font-size: 18px; }
    </style>
</head>
<body>
    <h1>☕ سێرڤەرەکە ئیش دەکات</h1>
    @if($qrCode)
        <p>بە مۆبایل ئەم QR ـە سکان بکە. ئەگەر هەمان لاپەڕە کرایەوە، پەیوەندییەکە دروستە.</p>
        <div class="qr">{!! $qrCode !!}</div>
        <p><code>{{ $url }}</code></p>
        <p>مۆبایلەکە دەبێت لەسەر هەمان WiFi بێت.</p>
    @endif
</body>
</html>
