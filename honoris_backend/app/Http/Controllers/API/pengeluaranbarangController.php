<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class PengeluaranbarangController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        try {
            $tanggalAwal = $request->input('tanggal_awal');
            $tanggalAkhir = $request->input('tanggal_akhir');
            $jenisDoc = $request->input('jenis_doc');
            $noBC = $request->input('no_bc');
            $pilihFilter = $request->input('pilih_filter');
            $isiFilter = $request->input('isi_filter');

            $query = DB::table('dosales_upl')
                ->select([
                    'hi_jnsbcdoc',
                    'hi_bcnum',
                    'packingslipid',
                    'hidate',
                    'custname',
                    'itemid',
                    'itemname',
                    'unitid',
                    'qty',
                    'amount',
                    'currencycode'
                ]);

            // Filter tanggal
            if ($tanggalAwal && $tanggalAkhir) {
                $query->whereBetween('hidate', [$tanggalAwal, $tanggalAkhir]);
            }

            // Filter jenis doc
            if ($jenisDoc && $jenisDoc !== 'Semua') {
                $query->where('hi_jnsbcdoc', $jenisDoc);
            }

            // Filter no BC
            if ($noBC) {
                $query->where('hi_bcnum', 'LIKE', '%' . $noBC . '%');
            }

            // Filter dinamis
            if ($pilihFilter && $isiFilter) {
                switch ($pilihFilter) {
                    case 'Jenis Doc':
                        $query->where('hi_jnsbcdoc', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'No BC':
                        $query->where('hi_bcnum', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'Tanggal BC':
                        $query->where('hi_bcdate', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'Tanggal Proses':
                        $query->where('hidate', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'No DO':
                        $query->where('packingslipid', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'Pembeli':
                        $query->where('custname', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'Kode Barang':
                        $query->where('itemid', 'LIKE', '%' . $isiFilter . '%');
                        break;
                    case 'Nama Barang':
                        $query->where('itemname', 'LIKE', '%' . $isiFilter . '%');
                        break;
                }
            }

            $total = $query->count();
            $results = $query->orderBy('hidate', 'desc')->limit(1000)->get();

            $data = [];
            foreach ($results as $row) {
                $data[] = [
                    'jenis_bc' => $row->hi_jnsbcdoc ?? '-',
                    'no_bc' => $row->hi_bcnum ?? '-',
                    'no_do' => $row->packingslipid ?? '-',
                    'tanggal_proses' => $row->hidate ?? '-',
                    'pembeli' => $row->custname ?? '-',
                    'kode_barang' => $row->itemid ?? '-',
                    'nama_barang' => $row->itemname ?? '-',
                    'sat' => $row->unitid ?? '-',
                    'jumlah' => number_format(floatval($row->qty ?? 0), 2, '.', ''),
                    'nilai_barang' => number_format(floatval($row->amount ?? 0), 2, '.', ''),
                    'curr' => $row->currencycode ?? 'IDR',
                ];
            }

            return response()->json([
                'success' => true,
                'message' => 'Data berhasil diambil',
                'data' => $data,
                'total_records' => $total,
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage(),
                'data' => [],
            ], 500);
        }
    }
}
  
