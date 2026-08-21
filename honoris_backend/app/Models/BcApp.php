<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BcApp extends Model
{
    use HasFactory;

    protected $table = 'bc_app';
    protected $primaryKey = 'lokasi';
    public $incrementing = false;
    protected $keyType = 'string';
    public $timestamps = false;

    protected $fillable = [
        'lokasi',
        'nama',
        'kawasan'
    ];

    public function tableStoks()
    {
        return $this->hasMany(TableStok::class, 'location', 'lokasi');
    }

    public function tableTransaks()
    {
        return $this->hasMany(TableTransak::class, 'location', 'lokasi');
    }
}
