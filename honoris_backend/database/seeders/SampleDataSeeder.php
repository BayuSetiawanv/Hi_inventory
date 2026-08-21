<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Product;
use App\Models\Transaction;
use Carbon\Carbon;

class SampleDataSeeder extends Seeder
{
    public function run()
    {
        // Create sample products
        $products = [
            [
                'name' => 'Laptop ASUS',
                'description' => 'Laptop untuk kerja',
                'price' => 8500000,
                'stock' => 2,
                'min_stock' => 5,
            ],
            [
                'name' => 'Mouse Wireless',
                'description' => 'Mouse tanpa kabel',
                'price' => 150000,
                'stock' => 10,
                'min_stock' => 5,
            ],
            [
                'name' => 'Keyboard Mechanical',
                'description' => 'Keyboard gaming',
                'price' => 750000,
                'stock' => 3,
                'min_stock' => 5,
            ],
        ];

        foreach ($products as $product) {
            Product::create($product);
        }

        // Create sample transactions for today
        $transactions = [
            [
                'transaction_code' => 'TRX-' . date('Ymd') . '-001',
                'total_amount' => 8500000,
                'transaction_date' => Carbon::now(),
                'status' => 'completed',
                'customer_name' => 'John Doe',
            ],
            [
                'transaction_code' => 'TRX-' . date('Ymd') . '-002',
                'total_amount' => 150000,
                'transaction_date' => Carbon::now(),
                'status' => 'completed',
                'customer_name' => 'Jane Smith',
            ],
        ];

        foreach ($transactions as $transaction) {
            Transaction::create($transaction);
        }
    }
}
