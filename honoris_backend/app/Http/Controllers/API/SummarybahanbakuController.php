<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;

class SummaryBahanBakuController extends Controller
{
    /**
     * GET /api/summary-bahan-baku
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'tanggal_awal'  => 'required|date_format:Y-m-d',
                'tanggal_akhir' => 'required|date_format:Y-m-d',
                'filter'        => 'nullable|string',
                'page'          => 'nullable|integer|min:1',
                'per_page'      => 'nullable|integer|min:1|max:100',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first(),
                    'data'    => [],
                ], 400);
            }

            $tanggalAwal  = $request->input('tanggal_awal');
            $tanggalAkhir = $request->input('tanggal_akhir');
            $filter       = $request->input('filter');
            $page         = (int) $request->input('page', 1);
            $perPage      = (int) $request->input('per_page', 50);

            // Base query (tanpa pagination)
            $base = DB::table('table_transak')
                ->select([
                    'itemid as kode_barang',
                    'itemname as nama_barang',
                    'unitid as sat',
                ])
                ->selectRaw('SUM(IF(transdate < ?, qty, 0)) as saldo_awal', [$tanggalAwal])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 2, qty, 0)) as pemasukan', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 0, qty, 0)) as pengeluaran', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 3, qty, 0)) as penyesuaian', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate <= ?, qty, 0)) as saldo_akhir', [$tanggalAkhir])
                ->selectRaw('MAX(ref) as keterangan')
                ->where('transdate', '<=', $tanggalAkhir)
                ->groupBy('itemid', 'itemname', 'unitid');

            if (!empty($filter)) {
                $base->where(function ($q) use ($filter) {
                    $q->where('itemid', 'LIKE', '%' . $filter . '%')
                      ->orWhere('itemname', 'LIKE', '%' . $filter . '%');
                });
            }

            // Total items (jumlah grup) – pakai subquery supaya count akurat
            $totalRecords = DB::query()->fromSub($base, 't')->count();

            // Data paginated
            $data = DB::query()
                ->fromSub($base, 't')
                ->orderBy('kode_barang')
                ->offset(($page - 1) * $perPage)
                ->limit($perPage)
                ->get();

            // Format angka jadi string (sesuai model Flutter kamu)
            $rows = $data->map(function ($r) {
                $sAwal  = (float) ($r->saldo_awal ?? 0);
                $in     = (float) ($r->pemasukan ?? 0);
                $out    = (float) ($r->pengeluaran ?? 0);
                $adj    = (float) ($r->penyesuaian ?? 0);
                $sAkhir = (float) ($r->saldo_akhir ?? ($sAwal + $in - $out + $adj));

                $fmt = fn ($n) => number_format((float)$n, 2, '.', '');

                return [
                    'kode_barang' => (string) ($r->kode_barang ?? ''),
                    'nama_barang' => (string) ($r->nama_barang ?? ''),
                    'sat'         => (string) ($r->sat ?? ''),
                    'saldo_awal'  => $fmt($sAwal),
                    'pemasukan'   => $fmt($in),
                    'pengeluaran' => $fmt($out),
                    'penyesuaian' => $fmt($adj),
                    'saldo_akhir' => $fmt($sAkhir),
                    'keterangan'  => (string) ($r->keterangan ?? ''),
                ];
            })->values();

            return response()->json([
                'success'       => true,
                'message'       => 'Data berhasil diambil',
                'data'          => $rows,
                'total_records' => (int) $totalRecords,
                'total_pages'   => (int) ceil($totalRecords / max($perPage, 1)),
                'current_page'  => (int) $page,
                'per_page'      => (int) $perPage,
                'filter'        => [
                    'tanggal_awal'  => $tanggalAwal,
                    'tanggal_akhir' => $tanggalAkhir,
                    'filter'        => $filter,
                ],
            ]);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage(),
                'data'    => [],
            ], 500);
        }
    }

    /**
     * POST /api/summary-bahan-baku/export
     */
    public function export(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'tanggal_awal'  => 'required|date_format:Y-m-d',
                'tanggal_akhir' => 'required|date_format:Y-m-d',
                'filter'        => 'nullable|string',
                'format'        => 'required|string|in:excel',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first(),
                ], 400);
            }

            $tanggalAwal  = $request->input('tanggal_awal');
            $tanggalAkhir = $request->input('tanggal_akhir');
            $filter       = $request->input('filter');

            $base = DB::table('table_transak')
                ->select([
                    'itemid as kode_barang',
                    'itemname as nama_barang',
                    'unitid as sat',
                ])
                ->selectRaw('SUM(IF(transdate < ?, qty, 0)) as saldo_awal', [$tanggalAwal])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 2, qty, 0)) as pemasukan', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 0, qty, 0)) as pengeluaran', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate BETWEEN ? AND ? AND transtype = 3, qty, 0)) as penyesuaian', [$tanggalAwal, $tanggalAkhir])
                ->selectRaw('SUM(IF(transdate <= ?, qty, 0)) as saldo_akhir', [$tanggalAkhir])
                ->selectRaw('MAX(ref) as keterangan')
                ->where('transdate', '<=', $tanggalAkhir)
                ->groupBy('itemid', 'itemname', 'unitid');

            if (!empty($filter)) {
                $base->where(function ($q) use ($filter) {
                    $q->where('itemid', 'LIKE', '%' . $filter . '%')
                      ->orWhere('itemname', 'LIKE', '%' . $filter . '%');
                });
            }

            $rows = $base->orderBy('itemid')->get();

            if ($rows->isEmpty()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Tidak ada data untuk diekspor',
                ], 404);
            }

            // === Generate Excel ===
            $spreadsheet = new Spreadsheet();
            $sheet = $spreadsheet->getActiveSheet();

            $sheet->setCellValue('A1', 'LAPORAN SUMMARY BAHAN BAKU');
            $sheet->setCellValue('A2', "Periode: {$tanggalAwal} s/d {$tanggalAkhir}");
            $sheet->mergeCells('A1:I1');
            $sheet->mergeCells('A2:I2');

            $headers = ['KODE BARANG','NAMA BARANG','SAT','SALDO AWAL','PEMASUKAN','PENGELUARAN','PENYESUAIAN','SALDO AKHIR','KETERANGAN'];
            foreach ($headers as $i => $h) {
                // $sheet->setCellValueByColumnAndRow($i + 1, 4, "fh");
            }

            $r = 5;
            foreach ($rows as $row) {
                $sheet->setCellValue("A{$r}", (string) $row->kode_barang);
                $sheet->setCellValue("B{$r}", (string) $row->nama_barang);
                $sheet->setCellValue("C{$r}", (string) $row->sat);
                $sheet->setCellValue("D{$r}", (float) ($row->saldo_awal ?? 0));
                $sheet->setCellValue("E{$r}", (float) ($row->pemasukan ?? 0));
                $sheet->setCellValue("F{$r}", (float) ($row->pengeluaran ?? 0));
                $sheet->setCellValue("G{$r}", (float) ($row->penyesuaian ?? 0));
                $sheet->setCellValue("H{$r}", (float) ($row->saldo_akhir ?? 0));
                $sheet->setCellValue("I{$r}", (string) ($row->keterangan ?? ''));
                $r++;
            }

            $sheet->getStyle('A1:I4')->getFont()->setBold(true);
            $sheet->getStyle('A4:I4')->getFill()->setFillType(\PhpOffice\PhpSpreadsheet\Style\Fill::FILL_SOLID);
            $sheet->getStyle('A4:I4')->getFill()->getStartColor()->setRGB('E3F2FD');
            foreach (range('A','I') as $col) {
                $sheet->getColumnDimension($col)->setAutoSize(true);
            }

            $fileName = 'summary_bahan_baku_' . date('YmdHis') . '.xlsx';
            $filePath = storage_path('app/public/exports/' . $fileName);
            if (!is_dir(dirname($filePath))) {
                mkdir(dirname($filePath), 0755, true);
            }
            (new Xlsx($spreadsheet))->save($filePath);

            return response()->json([
                'success'      => true,
                'message'      => 'File Excel berhasil dibuat',
                'file_name'    => $fileName,
                'file_path'    => $filePath,
                'download_url' => url('storage/exports/' . $fileName),
            ]);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal membuat file Excel: ' . $e->getMessage(),
            ], 500);
        }
    }
}
