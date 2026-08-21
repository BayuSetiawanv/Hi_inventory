<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class SummaryBarangJadiController extends Controller
{
    // GET /api/summary-barang-jadi
    public function index(Request $request)
    {
        $tanggalAwal   = $request->input('tanggal_awal');
        $tanggalAkhir  = $request->input('tanggal_akhir');
        $filter        = $request->input('filter');
        $page          = max(1, (int) $request->input('page', 1));
        $perPage       = max(1, (int) $request->input('per_page', 50));

        // Query dasar (jangan whereBetween; cukup batasi <= tanggal_akhir)
        $base = DB::table('table_transak')
            ->select('itemid as kode_barang', 'itemname as nama_barang', 'unitid as sat')
            ->selectRaw('SUM(CASE WHEN transdate < ? THEN qty ELSE 0 END) as saldo_awal', [$tanggalAwal])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 2 THEN qty ELSE 0 END) as pemasukan', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 0 THEN qty ELSE 0 END) as pengeluaran', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 3 THEN qty ELSE 0 END) as penyesuaian', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate <= ? THEN qty ELSE 0 END) as saldo_akhir', [$tanggalAkhir])
            ->selectRaw('MAX(ref) as keterangan')
            ->where('transdate', '<=', $tanggalAkhir)
            ->groupBy('itemid', 'itemname', 'unitid');

        if (!empty($filter)) {
            $base->where(function($q) use ($filter) {
                $q->where('itemid', 'like', "%{$filter}%")
                  ->orWhere('itemname', 'like', "%{$filter}%");
            });
        }

        // Hitung total baris (jumlah grup) dengan aman
        $totalItems = (clone $base)->get()->count();

        // Pagination
        $data = (clone $base)
            ->orderBy('itemid')
            ->offset(($page - 1) * $perPage)
            ->limit($perPage)
            ->get();

        return response()->json([
            'success'      => true,
            'message'      => 'Data loaded',
            'data'         => $data,
            'total_items'  => $totalItems,
            'current_page' => $page,
            'total_pages'  => (int) ceil($totalItems / $perPage),
        ]);
    }

    // POST /api/summary-barang-jadi/export
    public function export(Request $request)
    {
        $tanggalAwal   = $request->input('tanggal_awal');
        $tanggalAkhir  = $request->input('tanggal_akhir');
        $filter        = $request->input('filter');

        $base = DB::table('table_transak')
            ->select('itemid as kode_barang', 'itemname as nama_barang', 'unitid as sat')
            ->selectRaw('SUM(CASE WHEN transdate < ? THEN qty ELSE 0 END) as saldo_awal', [$tanggalAwal])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 2 THEN qty ELSE 0 END) as pemasukan', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 0 THEN qty ELSE 0 END) as pengeluaran', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate BETWEEN ? AND ? AND transtype = 3 THEN qty ELSE 0 END) as penyesuaian', [$tanggalAwal, $tanggalAkhir])
            ->selectRaw('SUM(CASE WHEN transdate <= ? THEN qty ELSE 0 END) as saldo_akhir', [$tanggalAkhir])
            ->selectRaw('MAX(ref) as keterangan')
            ->where('transdate', '<=', $tanggalAkhir)
            ->groupBy('itemid', 'itemname', 'unitid');

        if (!empty($filter)) {
            $base->where(function($q) use ($filter) {
                $q->where('itemid', 'like', "%{$filter}%")
                  ->orWhere('itemname', 'like', "%{$filter}%");
            });
        }

        $rows = (clone $base)->orderBy('itemid')->get();

        // Build CSV
        $filename = 'summary_barang_jadi_' . date('Ymd_His') . '.csv';
        $handle = fopen('php://temp', 'r+');
        fputcsv($handle, ['kode_barang','nama_barang','sat','saldo_awal','pemasukan','pengeluaran','penyesuaian','saldo_akhir','keterangan']);

        foreach ($rows as $r) {
            fputcsv($handle, [
                $r->kode_barang,
                $r->nama_barang,
                $r->sat,
                $r->saldo_awal,
                $r->pemasukan,
                $r->pengeluaran,
                $r->penyesuaian,
                $r->saldo_akhir,
                $r->keterangan,
            ]);
        }

        rewind($handle);
        $csv = stream_get_contents($handle);
        fclose($handle);

        $path = 'exports/' . $filename;
        Storage::disk('public')->put($path, $csv);

        return response()->json([
            'success'      => true,
            'message'      => 'Export berhasil',
            'download_url' => url('storage/' . $path),
            'file_name'    => $filename,
        ]);
    }
}
