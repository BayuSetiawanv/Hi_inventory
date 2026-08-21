<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Item extends Model
{
    use HasFactory;

    protected $table = 'items';
    protected $primaryKey = 'itemid';
    public $incrementing = false;
    protected $keyType = 'string';
    public $timestamps = false;

    protected $fillable = [
        'itemid',
        'itemname',
        'unitid',
        'customer',
        'custname',
        'amount',
        'warehouse'
    ];

    protected $casts = [
        'amount' => 'decimal:2'
    ];

    public function tableStoks()
    {
        return $this->hasMany(TableStok::class, 'itemid', 'id');
    }

    public function tableTransaks()
    {
        return $this->hasMany(TableTransak::class, 'itemid', 'itemid');
    }

    public function poReceipts()
    {
        return $this->hasMany(PoReceipt::class, 'itemid', 'itemid');
    }

    // public function opnames()
    // {
    //     return $this->hasMany(Opname::class, 'itemid', 'itemid');
    // }

    public function wips()
    {
        return $this->hasMany(Wip::class, 'itemid', 'itemid');
    }
}
