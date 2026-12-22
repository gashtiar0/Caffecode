<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Product extends Model
{
    // SoftDeletes: سڕینەوەی بەرهەم مێژووی فرۆشتن و داواکارییە کۆنەکان ناسڕێتەوە.
    use HasFactory, SoftDeletes;

    protected $fillable = ['name', 'price', 'category', 'image', 'is_available'];

    public const CATEGORIES = ['hot', 'cold', 'dessert', 'food', 'other'];

    protected $attributes = [
        'category' => 'other',
        'image' => 'default.png',
        'is_available' => true,
    ];

    protected $appends = ['image_url'];

    protected function casts(): array
    {
        return ['is_available' => 'boolean'];
    }

    public function getImageUrlAttribute(): string
    {
        return ! $this->image || $this->image === 'default.png'
            ? asset('images/bean.png')
            : asset('uploads/'.rawurlencode($this->image));
    }
}
