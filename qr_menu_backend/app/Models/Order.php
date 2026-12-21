<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    use HasFactory;

    // Fields that are allowed to be mass-assigned
    protected $fillable = [
        'table_id', 
        'total_price', 
        'status',
        'note',
    ];

    // Relationship between Order and Table (Each order belongs to one table)
    public function table()
    {
        return $this->belongsTo(Table::class);
    }

    // Relationship between Order and its Items (Each order can have multiple items)
    public function items()
    {
        return $this->hasMany(OrderItem::class);
    }
}