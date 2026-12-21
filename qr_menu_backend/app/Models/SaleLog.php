<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class SaleLog extends Model
{
    use HasFactory;
    protected $fillable = ['product_id', 'amount_sold', 'unit_price', 'sale_date'];

    public function product()
    {
        return $this->belongsTo(Product::class)->withTrashed();
    }

    protected function casts(): array
    {
        return ['sale_date' => 'datetime'];
    }
}