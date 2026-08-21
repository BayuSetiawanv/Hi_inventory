<?php

namespace App\Http\Controllers\API;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\JsonResponse;
use App\Http\Controllers\Controller;

class LaporanwipController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        try {
            // Ambil bulan dan tahun dari request
            $bulan = $request->input('bulan'); // format: 1-12
            $tahun = $request->input('tahun'); // format: 4 digit

            $query = DB::table('wipprod'); // Ganti ke tabel wipprod yang ada

            // Filter jika bulan & tahun ada
            if ($bulan && $tahun) {
                $query->whereMonth('datewip', $bulan)
                      ->whereYear('datewip', $tahun);
            }

            // Tambahkan limit untuk mencegah memory exhausted
            $data = $query->select([
                'itemid as kode_barang',
                'itemname as nama_barang',
                'unitid as sat',
                'qty as jumlah',
                'remark as keterangan'
            ])
            ->limit(100) // Batasi 100 record dulu
            ->get();

            return response()->json([
                'success' => true,
                'data' => $data
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error: ' . $e->getMessage()
            ], 500);
        }
    }
}
