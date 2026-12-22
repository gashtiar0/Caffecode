<?php

use App\Http\Controllers\OrderController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\TableController;
use Illuminate\Support\Facades\Route;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

// لاپەڕەی تاقیکردنەوەی پەیوەندی: لە کۆمپیوتەر QR ـێک پیشان دەدات بۆ سکانکردن بە مۆبایل
Route::get('/', fn () => view('home', [
    'url' => config('app.url'),
    'qrCode' => app()->isLocal() ? QrCode::size(260)->margin(1)->generate(config('app.url')) : null,
]));

// ئەو لینکەی لەناو QR ـی هەر مێزێکدایە
Route::get('/menu/{table:token}', [ProductController::class, 'showMenu'])->name('menu.show');
Route::post('/menu/{table:token}/order', [OrderController::class, 'storeOrder'])
    ->middleware('throttle:orders')
    ->name('order.submit');

Route::get('/lang/{locale}', function (string $locale) {
    if (in_array($locale, ['ku', 'ar', 'en'], true)) {
        session()->put('locale', $locale);
    }

    return redirect()->back();
});

// لاپەڕەی چاپکردنی QR: لینکەکە لە ئەپی بەڕێوەبەرەوە دێت
Route::get('/print-qr/{table}', [TableController::class, 'print'])
    ->middleware('signed:relative')
    ->name('tables.print');
