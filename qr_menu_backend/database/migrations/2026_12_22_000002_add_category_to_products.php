<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('products', fn (Blueprint $table) => $table->string('category', 20)->default('other'));

        // تەنها بەرهەمە نموونەییەکان پۆلێن دەکرێن
        foreach ([
            'hot' => ['tea', 'cappuccino', 'latte'],
            'cold' => ['smoothie', 'milkshake'],
            'dessert' => ['icecream', 'cake', 'crepe', 'waffle'],
        ] as $category => $names) {
            DB::table('products')
                ->whereIn('image', array_map(fn ($n) => "demo-{$n}.webp", $names))
                ->update(['category' => $category]);
        }
    }

    public function down(): void
    {
        Schema::table('products', fn (Blueprint $table) => $table->dropColumn('category'));
    }
};
