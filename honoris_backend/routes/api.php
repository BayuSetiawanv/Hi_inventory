<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Import semua controller dengan penulisan namespace benar
use App\Http\Controllers\API\HomeController;
use App\Http\Controllers\API\ItemController;
use App\Http\Controllers\API\MutasibarangjadiController;
use App\Http\Controllers\API\PemasukanbarangController;
use App\Http\Controllers\API\SummarybahanbakuController;
use App\Http\Controllers\API\summarybahanjadiController;
use App\Http\Controllers\API\LaporanwipController;
use App\Http\Controllers\API\StockopnmController;
use App\Http\Controllers\API\MutasibahanbakuController;
use App\Http\Controllers\API\MutasibarangsisaController;
use App\Http\Controllers\API\PengeluaranbarangController;
use App\Http\Controllers\API\UploadbarangkeluarController;
use App\Http\Controllers\API\UploadbarangmasukController;
use App\Http\Controllers\API\MutasimesinController;
use App\Http\Controllers\API\SummaryBarangJadiController;
use App\Http\Controllers\API\LoginController;

// Middleware Sanctum
Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// Contoh penulisan route
Route::get('/dashboard/home', [HomeController::class, 'index']);

// Pemasukan Barang
Route::get('/pemasukan', [PemasukanbarangController::class, 'index']);
Route::post('/pemasukan/export', [PemasukanbarangController::class, 'export']);

// Laporan WIP
Route::get('/laporanwip', [LaporanwipController::class, 'index']);

// Stock Opname
Route::get('/stockopname', [StockopnmController::class, 'index']);

// Mutasi Bahan Baku
Route::get('/mutasi-bahan-baku', [mutasibahanbakuController::class, 'index']);
Route::post('/mutasi-bahan-baku/export', [mutasibahanbakuController::class, 'export']);

// Mutasi Barang Jadi
Route::get('/mutasibarangjadi', [MutasibarangjadiController::class, 'index']);
Route::post('/mutasibarangjadi/export', [MutasibarangjadiController::class, 'export']);

// Mutasi Barang Sisa
Route::get('/mutasibarangsisa', [MutasibarangsisaController::class, 'index']);
Route::post('/mutasibarangsisa/export', [MutasibarangsisaController::class, 'export']);

// Pengeluaran Barang
Route::get('/pengeluaran-barang', [PengeluaranbarangController::class, 'index']);
Route::post('/pengeluaran-barang/export', [PengeluaranbarangController::class, 'export']);

// Summary Bahan Baku
Route::get('/summary-bahan-baku', [SummarybahanbakuController::class, 'index']);
Route::post('/summary-bahan-baku/export', [SummarybahanbakuController::class, 'export']);

// Upload Barang Keluar
Route::get('/upload-barang-keluar', [UploadbarangkeluarController::class, 'index']);
Route::post('/upload-barang-keluar/upload', [UploadbarangkeluarController::class, 'upload']);
Route::delete('/upload-barang-keluar/clear', [UploadbarangkeluarController::class, 'clear']);
Route::get('/upload-barang-keluar/template', [UploadbarangkeluarController::class, 'template']);

// Upload Barang Masuk
Route::get('/upload-barang-masuk', [UploadbarangmasukController::class, 'index']);
Route::post('/upload-barang-masuk/upload', [UploadbarangmasukController::class, 'upload']);
Route::delete('/upload-barang-masuk/clear', [UploadbarangmasukController::class, 'clear']);
Route::get('/upload-barang-masuk/template', [UploadbarangmasukController::class, 'template']);

// Mutasi Mesin
Route::get('/mutasimesin', [MutasimesinController::class, 'index']);
Route::post('/mutasimesin/export', [MutasimesinController::class, 'export']);

// Summary Barang Jadi
Route::get('/summary-barang-jadi', [SummaryBarangJadiController::class, 'index']);
Route::post('/summary-barang-jadi/export', [SummaryBarangJadiController::class, 'export']);

// Login
Route::post('/login', [LoginController::class, 'login']);

// Home Gallery
Route::get('/home/gallery', [HomeController::class, 'gallery']);
Route::get('/home/gallery', [HomeController::class, 'gallery']);
