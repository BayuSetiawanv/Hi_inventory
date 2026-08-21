<?php

namespace App\Http\Controllers\API;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\JsonResponse;
use App\Http\Controllers\Controller;

class MutasibahanbakuController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        try {
            // Ambil filter dari request
            $tahun = $request->input('tahun');
            $periode = $request->input('periode');

            $query = DB::table('hi_epte');

            // Filter tahun dan periode jika ada (case insensitive, trim)
            if ($tahun) {
                $query->where('tahun', $tahun);
            }
            if ($periode) {
                $periode = strtolower(trim($periode));

                if ($periode === 'jan-apr') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['jan', 'feb', 'mar', 'apr']);
                } elseif ($periode === 'mei-agts') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['mei', 'jun', 'jul', 'agt']);
                } elseif ($periode === 'sep-des') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['sep', 'okt', 'nov', 'des']);
                } elseif ($periode !== 'semua periode') {
                    $query->whereRaw('LOWER(TRIM(periode)) = ?', [$periode]);
                }
            }

            $data = $query->select([
                'itemid as kode_barang',
                'itemname as nama_barang',
                'unitid as sat',
                'periode',
                'tahun',
                'beg_4e as saldo_awal',
                'rec_4e as pemasukan',
                'iss_4e as pengeluaran',
                'end_4e as saldo_akhir',
                'adj_4e as penyesuaian',
                'opn_4e as stock_opname',
                'selisih',
                'remark as keterangan',
                'type_ept'
            ])
            ->whereNotNull('itemid')
            ->where('itemid', '!=', '')
            ->limit(1000)
            ->get();

            $data = $data->map(function ($row) {
                $row->kode_barang = trim($row->kode_barang ?: '-');
                $row->nama_barang = trim($row->nama_barang ?: '-');
                $row->sat = trim($row->sat ?: '-');
                $row->keterangan = trim($row->keterangan ?: '-');

                $saldoAwal = (float) ($row->saldo_awal ?? 0);
                $pemasukan = (float) ($row->pemasukan ?? 0);
                $pengeluaran = (float) ($row->pengeluaran ?? 0);
                $saldoAkhir = (float) ($row->saldo_akhir ?? 0);
                $penyesuaian = (float) ($row->penyesuaian ?? 0);
                $stockOpname = (float) ($row->stock_opname ?? 0);

                $selisih = $row->selisih !== null ? (float)$row->selisih : ($stockOpname - $saldoAkhir);

                $row->saldo_awal = number_format($saldoAwal, 2);
                $row->pemasukan = number_format($pemasukan, 2);
                $row->pengeluaran = number_format($pengeluaran, 2);
                $row->saldo_akhir = number_format($saldoAkhir, 2);
                $row->stock_opname = number_format($stockOpname, 2);

                $row->penyesuaian = $penyesuaian > 0 ? '+' . number_format($penyesuaian, 2) :
                                    ($penyesuaian < 0 ? number_format($penyesuaian, 2) : '0.00');

                $row->selisih = $selisih > 0 ? '+' . number_format($selisih, 2) :
                                 ($selisih < 0 ? number_format($selisih, 2) : '0.00');

                return $row;
            });

            // Ambil daftar tahun dan periode unik untuk filter dropdown di frontend
            $tahunList = DB::table('hi_epte')->distinct()->orderBy('tahun', 'desc')->pluck('tahun');
            $periodeList = DB::table('hi_epte')->distinct()->orderBy('periode')->pluck('periode');

            // Tambahkan debug info jika data kosong
            $debug = [];
            if ($data->isEmpty()) {
                $debug['filter_tahun'] = $tahun;
                $debug['filter_periode'] = $periode;
                $debug['periode_db_sample'] = DB::table('hi_epte')->distinct()->pluck('periode');
            }

            return response()->json([
                'success' => true,
                'data' => $data,
                'tahun_list' => $tahunList,
                'periode_list' => $periodeList,
                'message' => 'Data mutasi bahan baku berhasil diambil',
                'debug' => $debug, // opsional, bisa dihapus jika tidak perlu
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'data' => [],
                'message' => 'Error: ' . $e->getMessage()
            ], 500);
        }
    }

    public function export(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => 'Export Excel berhasil (fitur belum diimplementasikan)'
        ]);
    }
}
