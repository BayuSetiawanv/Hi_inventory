<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\IOFactory;
use Carbon\Carbon;

class UploadbarangmasukController extends Controller
{
    /**
     * Get uploaded data with pagination
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'page' => 'nullable|integer|min:1',
                'per_page' => 'nullable|integer|min:1|max:100',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first(),
                    'data' => []
                ], 400);
            }

            $page = (int) $request->input('page', 1);
            $perPage = (int) $request->input('per_page', 10);

            $uploadData = $this->getUploadData($page, $perPage);

            return response()->json([
                'success' => true,
                'message' => 'Data berhasil diambil',
                'data' => $uploadData['data'],
                'total_records' => $uploadData['total'],
                'total_pages' => $uploadData['total_pages'],
                'current_page' => $page,
                'per_page' => $perPage,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage(),
                'data' => []
            ], 500);
        }
    }

    /**
     * Clear all uploaded data
     */
    public function clear(): JsonResponse
    {
        try {
            $deleted = DB::table('poreceipt_upl')->delete();

            return response()->json([
                'success' => true,
                'message' => "Berhasil menghapus {$deleted} data upload"
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghapus data: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get upload data with pagination
     */
    private function getUploadData($page = 1, $perPage = 10): array
    {
        $query = DB::table('poreceipt_upl')
            ->select([
                'nfile',
                'hi_jnsbcdoc',
                'hi_bcnum',
                'hi_bcdate',
                'purchid',
                'packingslipid',
                'hidate',
                'vendor',
                'vendname',
                'itemid',
                'itemname',
                'unitid',
                'qty',
                'amount',
                'currencycode',
                'userupld',
                'tanggalupld',
                'typmodul',
                'hi_nokontrak',
            ]);

        $total = $query->count();
        $totalPages = (int) ceil($total / $perPage);

        $offset = ($page - 1) * $perPage;
        $results = $query->offset($offset)->limit($perPage)->orderBy('hidate', 'desc')->get();

        $uploadData = [];

        foreach ($results as $row) {
            $uploadData[] = [
                'nfile'         => (string) ($row->nfile ?? ''),
                'hi_jnsbcdoc'   => (string) ($row->hi_jnsbcdoc ?? ''),
                'hi_bcnum'      => (string) ($row->hi_bcnum ?? ''),
                'hi_bcdate'     => (string) ($row->hi_bcdate ?? ''),
                'purchid'       => (string) ($row->purchid ?? ''),
                'packingslipid' => (string) ($row->packingslipid ?? ''),
                'hidate'        => (string) ($row->hidate ?? ''),
                'vendor'        => (string) ($row->vendor ?? ''),
                'vendname'      => (string) ($row->vendname ?? ''),
                'itemid'        => (string) ($row->itemid ?? ''),
                'itemname'      => (string) ($row->itemname ?? ''),
                'unitid'        => (string) ($row->unitid ?? ''),
                'qty'           => (float) ($row->qty ?? 0),
                'amount'        => (float) ($row->amount ?? 0),
                'currencycode'  => (string) ($row->currencycode ?? ''),
                'userupld'      => (string) ($row->userupld ?? ''),
                'tanggalupld'   => (string) ($row->tanggalupld ?? ''),
                'typmodul'      => (string) ($row->typmodul ?? ''),
                'hi_nokontrak'  => (string) ($row->hi_nokontrak ?? ''),
            ];
        }

        return [
            'data' => $uploadData,
            'total' => $total,
            'total_pages' => $totalPages
        ];
    }

    /**
     * Format date from Excel
     */
    private function formatDate($dateValue): ?string
    {
        if (empty($dateValue)) {
            return null;
        }

        try {
            if (is_numeric($dateValue)) {
                $date = \PhpOffice\PhpSpreadsheet\Shared\Date::excelToDateTimeObject($dateValue);
                return $date->format('Y-m-d');
            }

            $date = Carbon::parse($dateValue);
            return $date->format('Y-m-d');

        } catch (\Exception $e) {
            return null;
        }
    }
}
