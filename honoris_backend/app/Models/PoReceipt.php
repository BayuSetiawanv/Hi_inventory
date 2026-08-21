<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PoReceipt extends Model
{
    use HasFactory;

    protected $table = 'poreceipt';
    public $timestamps = false;

    protected $fillable = [
        'hi_lnsbodoc',
        'hi_bonum',
        'hi_bodate',
        'purchid',
        'packingslipid',
        'hidate',
        'vendor',
        'vendname',
        'itemid',
        'itemname',
        'unitid',
        'qty',
        'amount',
        'currencycode'
    ];

    protected $casts = [
        'hi_bodate' => 'date',
        'hidate' => 'date',
        'qty' => 'decimal:4',
        'amount' => 'decimal:2'
    ];

    public function item()
    {
        return $this->belongsTo(Item::class, 'itemid', 'itemid');
    }

    // Scope untuk filter PO Receipt
    public function scopeByVendor($query, $vendor)
    {
        return $query->where('vendor', $vendor);
    }

    public function scopeByDateRange($query, $startDate, $endDate)
    {
        return $query->whereBetween('hidate', [$startDate, $endDate]);
    }
}
