<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class PemasukanBarangController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        try {
            $tanggalAwal = $request->input('tanggal_awal');
            $tanggalAkhir = $request->input('tanggal_akhir');

            $query = DB::table('poreceipt_upl')
                ->select([
                    'hi_jnsbcdoc',
                    'hi_bcnum',
                    'packingslipid',
                    'hidate',
                    'itemid',
                    'itemname',
                    'unitid',
                    'qty',
                    'amount',
                    'currencycode',
                    'vendname'
                ]);

            // Filter tanggal jika ada
            if ($tanggalAwal && $tanggalAkhir) {
                $query->whereBetween('hidate', [$tanggalAwal, $tanggalAkhir]);
            }

            $results = $query->orderBy('hidate', 'desc')->limit(1000)->get();

            $data = [];
            foreach ($results as $row) {
                $data[] = [
                    'hi_jnsbcdoc' => $row->hi_jnsbcdoc ?? '',
                    'hi_bcnum' => $row->hi_bcnum ?? '',
                    'packingslipid' => $row->packingslipid ?? '',
                    'hidate' => $row->hidate ?? '',
                    'itemid' => $row->itemid ?? '',
                    'itemname' => $row->itemname ?? '',
                    'unitid' => $row->unitid ?? '',
                    'qty' => floatval($row->qty ?? 0),
                    'amount' => floatval($row->amount ?? 0),
                    'currencycode' => $row->currencycode ?? '',
                    'vendname' => $row->vendname ?? '',
                ];
            }

            return response()->json([
                'success' => true,
                'data' => $data,
                'message' => 'Data berhasil diambil'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'data' => [],
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }
}
