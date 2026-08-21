<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Carbon\Carbon;

class Transaction extends Model
{
    use HasFactory;

    protected $fillable = [
        'transaction_code',
        'total_amount',
        'transaction_date',
        'status',
        'customer_name'
    ];

    protected $casts = [
        'total_amount' => 'decimal:2',
        'transaction_date' => 'datetime'
    ];

    public function scopeToday($query)
    {
        return $query->whereDate('transaction_date', Carbon::today());
    }

    public static function getTodayTransactionsCount()
    {
        return self::today()->count();
    }

    public static function getTodayTransactionsTotal()
    {
        return self::today()->sum('total_amount');
    }
}
