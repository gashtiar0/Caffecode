<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        // کۆدی هەڕەمەکی بۆ هەر مێزێک
        Schema::table('tables', function (Blueprint $table) {
            $table->string('token', 40)->nullable()->unique();
        });
        foreach (DB::table('tables')->pluck('id') as $id) {
            DB::table('tables')->where('id', $id)->update(['token' => Str::random(20)]);
        }

        // سڕینەوەی نەرم بۆ بەرهەمەکان
        Schema::table('products', function (Blueprint $table) {
            $table->softDeletes();
            $table->decimal('price', 12, 2)->change();
        });

        // decimal(8,2) لە 999,999 دینار زیاتر هەڵناگرێت
        Schema::table('orders', function (Blueprint $table) {
            $table->decimal('total_price', 12, 2)->default(0)->change();
            $table->index(['status', 'id']);
        });
        Schema::table('order_items', function (Blueprint $table) {
            $table->decimal('price', 12, 2)->change();
        });

        // نرخی کاتی فرۆشتن، بۆ ئەوەی گۆڕینی نرخ داهاتی کۆن نەگۆڕێت
        Schema::table('sale_logs', function (Blueprint $table) {
            $table->decimal('unit_price', 12, 2)->default(0);
        });
        // بۆ فرۆشتنە کۆنەکان تەنها نرخی ئێستا لەبەردەستە
        foreach (DB::table('products')->get(['id', 'price']) as $product) {
            DB::table('sale_logs')->where('product_id', $product->id)->update(['unit_price' => $product->price]);
        }
    }

    public function down(): void
    {
        Schema::table('sale_logs', fn (Blueprint $table) => $table->dropColumn('unit_price'));
        Schema::table('orders', fn (Blueprint $table) => $table->dropIndex(['status', 'id']));
        Schema::table('products', fn (Blueprint $table) => $table->dropSoftDeletes());
        Schema::table('tables', function (Blueprint $table) {
            $table->dropUnique(['token']);
            $table->dropColumn('token');
        });
    }
};
