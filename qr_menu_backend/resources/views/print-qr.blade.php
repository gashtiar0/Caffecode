<!DOCTYPE html>
<html lang="en" dir="ltr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Print QR - Table {{ $table->table_number }}</title>
    <style>
        body {
            font-family: 'Tahoma', sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background-color: #F7F3EB;
        }
        .card {
            background: white;
            padding: 40px 60px;
            border-radius: 20px;
            box-shadow: 0 10px 25px rgba(109, 76, 65, 0.2);
            text-align: center;
            border: 5px solid #6D4C41;
        }
        h1 {
            color: #6D4C41;
            font-size: 35px;
            margin-bottom: 5px;
            margin-top: 0;
        }
        .table-number {
            color: #000000;
            font-size: 28px;
            font-weight: bold;
            margin-bottom: 30px;
        }
        .qr svg {
            width: 300px;
            height: 300px;
            border: 10px solid #fff;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-radius: 15px;
        }
        .instruction {
            color: #000000;
            font-size: 18px;
            margin-top: 25px;
            font-weight: bold;
        }
        
        @media print {
            .no-print { display: none; }
            body {
                background-color: white;
            }
            .card {
                box-shadow: none;
                border: 3px solid #000;
            }
        }
    </style>
</head>
<body onload="window.print()">

    <div class="card">
        <h1>Welcome To Our Cafe ☕</h1>
        <div class="table-number">Table {{ $table->table_number }}</div>
        
        <div class="qr">{!! $qrCode !!}</div>
        
        <div class="instruction">Scan to view our menu</div>
        {{-- لە چاپدا دەرناکەوێت: بۆ ئەوەی بزانیت QR ـەکە بۆ کوێ دەڕوات --}}
        <p class="no-print" dir="ltr"><a href="{{ $table->menuUrl() }}">{{ $table->menuUrl() }}</a></p>
        @if(preg_match('#//(localhost|127\.|10\.0\.2\.2)#', $table->menuUrl()))
            <p class="no-print" style="color: #B71C1C; font-weight: bold;">ئەم QR ـە لە مۆبایل ناکرێتەوە! سێرڤەرەکە بە start.bat هەڵبکە و ئەم لاپەڕەیە نوێ بکەرەوە.</p>
        @endif
    </div>

</body>
</html>