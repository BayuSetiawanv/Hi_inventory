<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TableStok extends Model
{
    use HasFactory;

    protected $table = 'table_stok';
    public $timestamps = false;

    protected $fillable = [
        'itemid',
        'itemname',
        'unitid',
        'mas_loc',
        'location',
        'qty',
        'periode'
    ];

    protected $casts = [
        'qty' => 'decimal:4',
        'periode' => 'date'
    ];

    public function item()
    {
        return $this->belongsTo(Item::class, 'itemid', 'itemid');
    }

    public function location()
    {
        return $this->belongsTo(BcApp::class, 'location', 'lokasi');
    }

    // Scope untuk filter stok
    public function scopeByLocation($query, $location)
    {
        return $query->where('location', $location);
    }

    public function scopeByPeriode($query, $periode)
    {
        return $query->where('periode', $periode);
    }

    public function scopeWithStock($query)
    {
        return $query->where('qty', '>', 0);
    }
}
