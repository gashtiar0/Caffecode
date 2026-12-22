<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\TableController;
use Illuminate\Support\Facades\Route;

Route::prefix('admin')->group(function () {
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1');

    // هەموو ئەمانە پێویستیان بە چوونەژوورەوەی بەڕێوەبەر هەیە
    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);

        Route::get('/orders', [OrderController::class, 'getOrders']);
        Route::post('/orders/{id}/complete', [OrderController::class, 'completeOrder'])->whereNumber('id');
        Route::delete('/orders/{id}', [OrderController::class, 'deleteOrder'])->whereNumber('id');

        Route::get('/products', [ProductController::class, 'getProducts']);
        Route::post('/products/add', [ProductController::class, 'storeProduct']);
        Route::put('/products/{product}', [ProductController::class, 'updateProduct']);
        Route::put('/products/{product}/price', [ProductController::class, 'updatePrice']);
        Route::put('/products/{product}/availability', [ProductController::class, 'updateAvailability']);
        Route::delete('/products/{product}', [ProductController::class, 'deleteProduct']);

        Route::get('/tables', [TableController::class, 'index']);
        Route::post('/tables', [TableController::class, 'store']);

        Route::get('/analytics', [OrderController::class, 'getAnalytics']);
    });
});
