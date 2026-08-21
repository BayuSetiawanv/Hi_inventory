<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class HomeController extends Controller
{
    public function index(): JsonResponse
    {
    // Tanggal hari ini
    $tanggal = date('2023-11-14');

        // Total produk: jumlah item unik di table_stok (berdasarkan itemid)
        // Total produk: jumlah item unik di table_stok (berdasarkan itemid)
        $totalProduk = DB::table('table_transak')
            ->where('transtype', 2)
            ->distinct('itemid')
            ->count('itemid');

        // Stok rendah: itemid yang total qty-nya < 10
        $stokRendah = DB::table('table_stok')
            ->select('itemid', DB::raw('SUM(qty) as total_qty'))
            ->groupBy('itemid')
            ->havingRaw('SUM(qty) < 10')
            ->get()
            ->count();

        // Transaksi hari ini
        $transaksiTanggal = DB::table('table_transak')
            ->whereDate('transdate', $tanggal)
            ->count();

        // Total transaksi hari ini
        $totalTransaksiTanggal = DB::table('table_transak')
            ->whereDate('transdate', $tanggal)
            ->sum('qty');

        return response()->json([
            'success' => true,
            'total_produk' => $totalProduk,
            'stok_rendah' => $stokRendah,
            'transaksi_tanggal' => $transaksiTanggal,
            'total_transaksi_tanggal' => $totalTransaksiTanggal,
        ]);
    }

    /**
     * Endpoint untuk galeri gambar HONORIS.
     * GET /api/home/gallery
     */
    public function gallery(): JsonResponse
    {
        $baseUrl = url('images');
        // Ambil data galeri dari database
        $dbGallery = DB::table('gallery_images')
            ->select('url', 'label')
            ->get();

        if ($dbGallery->count() > 0) {
            // Format hasil query ke array
            $gallery = $dbGallery->map(function ($item) use ($baseUrl) {
                // Jika url sudah absolute, gunakan langsung, jika tidak, tambahkan baseUrl
                $imgUrl = (preg_match('/^http/', $item->url)) ? $item->url : ($baseUrl . '/' . ltrim($item->url, '/'));
                return [
                    'url' => $imgUrl,
                    'label' => $item->label,
                ];
            })->toArray();
        } else {
            // Fallback ke default jika database kosong
            $gallery = [
                [
                    'url' => $baseUrl . '/foto1.jpg',
                    'label' => 'Foto 1'
                ],
                [
                    'url' => $baseUrl . '/foto2.jpg',
                    'label' => 'Foto 2'
                ],
                [
                    'url' => $baseUrl . '/foto3.jpg',
                    'label' => 'Foto 3'
                ],
                [
                    'url' => $baseUrl . '/foto4.jpg',
                    'label' => 'Foto 4'
                ],
                [
                    'url' => $baseUrl . '/foto5.jpg',
                    'label' => 'Foto 5'
                ],
            ];
        }

        return response()->json([
            'success' => true,
            'gallery' => $gallery,
        ]);
    }
}
