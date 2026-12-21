<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id', 
        'product_id', 
        'quantity', 
        'price'
    ];

    // Relationship between this item and the main order
    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    // Relationship between this item and the specific product
    public function product()
    {
        return $this->belongsTo(Product::class)->withTrashed();
    }
}