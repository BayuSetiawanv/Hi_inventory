<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Wip extends Model
{
    use HasFactory;

    protected $table = 'wip';
    public $timestamps = false;

    protected $fillable = [
        'prodid',
        'datewip',
        'itemid',
        'itemname',
        'unitid',
        'qty',
        'remark'
    ];

    protected $casts = [
        'datewip' => 'date',
        'qty' => 'decimal:4'
    ];

    public function item()
    {
        return $this->belongsTo(Item::class, 'itemid', 'itemid');
    }

    // Scope untuk filter WIP
    public function scopeByProdId($query, $prodId)
    {
        return $query->where('prodid', $prodId);
    }

    public function scopeByDateRange($query, $startDate, $endDate)
    {
        return $query->whereBetween('datewip', [$startDate, $endDate]);
    }
}
