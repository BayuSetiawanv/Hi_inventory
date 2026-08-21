<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'description',
        'price',
        'stock',
        'min_stock',
        'category_id'
    ];

    protected $casts = [
        'price' => 'decimal:2',
        'stock' => 'integer',
        'min_stock' => 'integer'
    ];

    public function scopeLowStock($query)
    {
        return $query->whereColumn('stock', '<=', 'min_stock');
    }

    public static function getTotalProducts()
    {
        return (int) self::count();
    }

    public static function getLowStockCount()
    {
        return (int) self::lowStock()->count();
    }

    public static function getLowStockProducts($limit = 5)
    {
        return self::lowStock()
            ->take($limit)
            ->get(['id', 'name', 'stock', 'min_stock'])
            ->map(function ($product) {
                return [
                    'id' => (int) $product->id,
                    'name' => (string) $product->name,
                    'stock' => (int) $product->stock,
                    'min_stock' => (int) $product->min_stock,
                ];
            });
    }
}
