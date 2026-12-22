<!DOCTYPE html>
<html lang="ckb" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QR - {{ $table->table_number }}</title>
    @include('partials.theme')
    <style>
        body { min-height: 100vh; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 20px; text-align: center; }
        .ticket { width: 100%; max-width: 380px; background: var(--green); color: #fff; border-radius: 32px; padding: 28px; print-color-adjust: exact; -webkit-print-color-adjust: exact; }
        .brand { display: flex; justify-content: center; align-items: center; gap: 10px; font-size: 26px; font-weight: 800; }
        .qr { background: #fff; border-radius: 22px; padding: 14px; margin: 20px 0; } .qr svg { width: 100%; height: auto; display: block; }
        .number { font-size: 30px; font-weight: 800; } .ticket p { margin: 4px 0 0; }
        .link { overflow-wrap: anywhere; }
        @media print { .no-print { display: none; } body { background: #fff; } }
    </style>
</head>
<body onload="window.print()">
    @php(app()->setLocale('ku'))
    <div class="ticket">
        <div class="brand">@include('partials.logo') {{ config('app.name') }}</div>
        <div class="qr">{!! $qrCode !!}</div>
        <div class="number">{{ __('table') }} {{ $table->table_number }}</div>
        <p>{{ __('scan') }}</p>
    </div>
    {{-- لە چاپدا دەرناکەوێت: بۆ ئەوەی بزانیت QR ـەکە بۆ کوێ دەڕوات --}}
    <p class="no-print link" dir="ltr"><a href="{{ $table->menuUrl() }}">{{ $table->menuUrl() }}</a></p>
    @if(preg_match('#//(localhost|127\.|10\.0\.2\.2)#', $table->menuUrl()))
        <p class="no-print" style="color: #9F2D20; font-weight: bold;">ئەم QR ـە لە مۆبایل ناکرێتەوە! سێرڤەرەکە بە start.bat هەڵبکە و ئەم لاپەڕەیە نوێ بکەرەوە.</p>
    @endif
</body>
</html>
