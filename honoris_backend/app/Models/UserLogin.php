<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserLogin extends Model
{
    use HasFactory;

    protected $table = 'user_login';
    public $timestamps = false;

    protected $fillable = [
        'userid',
        'username',
        'datelogin',
        'jamlogin'
    ];

    protected $casts = [
        'datelogin' => 'date',
        'jamlogin' => 'datetime:H:i:s'
    ];

    // Scope untuk filter login
    public function scopeByUser($query, $userId)
    {
        return $query->where('userid', $userId);
    }

    public function scopeByDateRange($query, $startDate, $endDate)
    {
        return $query->whereBetween('datelogin', [$startDate, $endDate]);
    }
}
