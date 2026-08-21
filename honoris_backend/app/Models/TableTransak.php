<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TableTransak extends Model
{
    use HasFactory;

    protected $table = 'table_transak';
    public $timestamps = false;

    protected $fillable = [
        'itemid',
        'itemname',
        'transtype',
        'stat_rec',
        'stat_iss',
        'transdate',
        'ref',
        'mas_loc',
        'location',
        'to_masloc',
        'to_location',
        'unitid',
        'qty',
        'bc_date',
        'bcnum',
        'dok_bc'
    ];

    protected $casts = [
        'transdate' => 'date',
        'bc_date' => 'date',
        'qty' => 'decimal:4',
        'transtype' => 'integer',
        'stat_rec' => 'boolean',
        'stat_iss' => 'boolean'
    ];

    public function item()
    {
        return $this->belongsTo(Item::class, 'itemid', 'itemid');
    }

    public function location()
    {
        return $this->belongsTo(BcApp::class, 'location', 'lokasi');
    }

    public function toLocation()
    {
        return $this->belongsTo(BcApp::class, 'to_location', 'lokasi');
    }

    // Scope untuk filter transaksi
    public function scopeReceipt($query)
    {
        return $query->where('transtype', 2);
    }

    public function scopeIssue($query)
    {
        return $query->where('transtype', 0);
    }

    public function scopeByLocation($query, $location)
    {
        return $query->where('location', $location);
    }

    public function scopeByDateRange($query, $startDate, $endDate)
    {
        return $query->whereBetween('transdate', [$startDate, $endDate]);
    }
}
