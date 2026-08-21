<?php

namespace App\Http\Controllers\API;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\JsonResponse;
use App\Http\Controllers\Controller;

class stockopnmController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        try {
            // Ambil parameter filter dari request
            $bulan = $request->input('bulan'); // format: 1-12
            $tahun = $request->input('tahun'); // format: 4 digit
            $noBeritaAcara = $request->input('noBeritaAcara');

            $query = DB::table('opname'); // Ganti sesuai nama tabel yang benar

            // Filter berdasarkan bulan & tahun jika ada
            if ($bulan && $tahun) {
                $query->where('bulan', str_pad($bulan, 2, '0', STR_PAD_LEFT))
                      ->where('tahun', (string)$tahun);
            }


            // Filter berdasarkan No Berita Acara jika ada
            if ($noBeritaAcara) {
                $query->where('nosopname', $noBeritaAcara);
            }

            // Ambil data dengan kolom yang sesuai dari gambar
            $data = $query->select([
                'nosopname as no_berita_acara',
                'nfile',
                'itemid as kode_barang',
                'itemname as nama_barang',
                'unitid as sat',
                'qty as jumlah',
                'qtyact as actual',
                'qtydev as deviasi',
                'remark as keterangan'
            ])
            ->whereNotNull('itemid') // Filter data kosong
            ->where('itemid', '!=', '') // Filter itemid kosong
            ->limit(1000) // Batasi untuk performa
            ->get();

            // Format deviasi dengan tanda + atau -
            $data = $data->map(function ($row) {
                // Trim whitespace dari semua field string
                $row->no_berita_acara = trim($row->no_berita_acara ?: '-');
                $row->kode_barang = trim($row->kode_barang ?: '-');
                $row->nama_barang = trim($row->nama_barang ?: '-');
                $row->sat = trim($row->sat ?: '-');
                $row->keterangan = trim($row->keterangan ?: '-');

                // Convert string numbers to proper numeric types
                $row->jumlah = is_numeric($row->jumlah) ? (float)$row->jumlah : 0.0;
                $row->actual = is_numeric($row->actual) ? (float)$row->actual : 0.0;
                $row->deviasi = is_numeric($row->deviasi) ? (float)$row->deviasi : 0.0;

                // Format deviasi dengan tanda + atau - (untuk display)
                if ($row->deviasi > 0) {
                    $row->deviasi_formatted = '+' . $row->deviasi;
                } elseif ($row->deviasi < 0) {
                    $row->deviasi_formatted = (string)$row->deviasi;
                } else {
                    $row->deviasi_formatted = '0';
                }

                return $row;
            });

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

    public function getYearOptions(): JsonResponse
    {
        try {
            $currentYear = (int)date('Y');
            $startYear = 2016;

            $years = [];
            for ($year = $currentYear; $year >= $startYear; $year--) {
                $years[] = [
                    'value' => $year,
                    'label' => (string)$year
                ];
            }

            return response()->json([
                'success' => true,
                'data' => $years
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error: ' . $e->getMessage()
            ], 500);
        }
    }
}
