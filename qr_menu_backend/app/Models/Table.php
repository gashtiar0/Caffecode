<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Table extends Model
{
    use HasFactory;

    protected $fillable = ['table_number'];

    protected static function booted(): void
    {
        // هەر مێزێک کۆدێکی هەڕەمەکی هەیە، بۆ ئەوەی کەس نەتوانێت بە گۆڕینی
        // ژمارەی ناو لینکەکە داواکاری بۆ مێزێکی تر بنێرێت.
        static::creating(function (Table $table) {
            $table->token ??= Str::random(20);
        });
    }

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    /** ئەو لینکەی دەخرێتە ناو QR ـەکە. ناونیشانەکە لە APP_URL وەردەگیرێت. */
    public function menuUrl(): string
    {
        return rtrim(config('app.url'), '/').'/menu/'.$this->token;
    }
}
