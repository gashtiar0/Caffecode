<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
public function up()
{
    Schema::create('sale_logs', function (Blueprint $table) {
        $table->id();
        $table->foreignId('product_id')->constrained('products')->onDelete('cascade'); // Foreign Key
        $table->integer('amount_sold'); // چەند دانەی لێ فرۆشراوە لەم کاتەدا
        $table->timestamp('sale_date')->useCurrent(); // کاتی فرۆشتنەکە
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('sale_logs');
    }
};
