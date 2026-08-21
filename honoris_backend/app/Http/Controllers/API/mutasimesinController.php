<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\Style\Alignment;
use PhpOffice\PhpSpreadsheet\Style\Border;
use Carbon\Carbon;
use PhpOffice\PhpSpreadsheet\Style\Fill;

    class MutasimesinController extends Controller
    {
    /**
     * Get mutasi mesin data with filters
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'periode' => 'required|string|in:JAN-APR,MAY-AUG,SEP-DEC,Semua Periode',
                'tahun' => 'required|digits:4|integer|min:2014',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first(),
                    'data' => []
                ], 400);
            }

            $periode = $request->input('periode');
            $tahun = $request->input('tahun');
            $page = max(1, (int) $request->input('page', 1));
            $perPage = max(1, (int) $request->input('per_page', 50));

            $query = DB::table('hi_epte')
                ->select([
                    'itemid as kode_mesin',
                    'itemname as nama_mesin',
                    'unitid as sat',
                    'beg_4e as saldo_awal',
                    'rec_4e as pemasukan',
                    'iss_4e as pengeluaran',
                    'adj_4e as penyesuaian',
                    'end_4e as saldo_akhir',
                    'opn_4e as stock_opname',
                    'selisih',
                    'remark as keterangan',
                    'type_ept'
                ])
                ->whereNotNull('itemid')
                ->where('itemid', '!=', '')
                ->where('periode', $periode)
                ->where('tahun', $tahun);

            $total = $query->count();
            $results = $query->orderBy('itemid')->offset(($page - 1) * $perPage)->limit($perPage)->get();

            $mutasiData = [];

            foreach ($results as $row) {
                $saldoAwal = is_numeric($row->saldo_awal) ? (float)$row->saldo_awal : 0.0;
                $pemasukan = is_numeric($row->pemasukan) ? (float)$row->pemasukan : 0.0;
                $pengeluaran = is_numeric($row->pengeluaran) ? (float)$row->pengeluaran : 0.0;
                $penyesuaian = is_numeric($row->penyesuaian) ? (float)$row->penyesuaian : 0.0;
                $saldoAkhir = is_numeric($row->saldo_akhir) ? (float)$row->saldo_akhir : 0.0;
                $stockOpname = is_numeric($row->stock_opname) ? (float)$row->stock_opname : 0.0;
                $selisih = is_numeric($row->selisih) ? (float)$row->selisih : ($stockOpname - $saldoAkhir);

                $mutasiData[] = [
                    'kode_mesin' => trim($row->kode_mesin ?: '-'),
                    'nama_mesin' => trim($row->nama_mesin ?: '-'),
                    'sat' => trim($row->sat ?: '-'),
                    'saldo_awal' => number_format($saldoAwal, 0, '.', ''),
                    'pemasukan' => number_format($pemasukan, 0, '.', ''),
                    'pengeluaran' => number_format($pengeluaran, 0, '.', ''),
                    'penyesuaian' => $penyesuaian > 0 ? '+' . number_format($penyesuaian, 0, '.', '') : number_format($penyesuaian, 0, '.', ''),
                    'saldo_akhir' => number_format($saldoAkhir, 0, '.', ''),
                    'stock_opname' => number_format($stockOpname, 0, '.', ''),
                    'selisih' => $selisih > 0 ? '+' . number_format($selisih, 0, '.', '') : number_format($selisih, 0, '.', ''),
                    'keterangan' => trim($row->keterangan ?: '-'),
                    'type_ept' => $row->type_ept ?? '',
                ];
            }

            return response()->json([
                'success' => true,
                'message' => 'Data berhasil diambil',
                'data' => $mutasiData,
                'total_records' => $total,
                'total_pages' => ceil($total / $perPage),
                'current_page' => $page,
                'per_page' => $perPage,
                'filter' => [
                    'periode' => $periode,
                    'tahun' => $tahun
                ]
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
     * Export mutasi mesin to Excel
     */
    public function export(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'periode' => 'required|string|in:JAN-APR,MAY-AUG,SEP-DEC,Semua Periode',
                'tahun' => 'required|string|digits:4|min:2014',
                'format' => 'required|string|in:excel',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first()
                ], 400);
            }

            $periode = $request->input('periode');
            $tahun = $request->input('tahun');

            // Get periode range
            $periodeRange = $this->getPeriodeRange($periode, $tahun);

            // Get data
            $mutasiData = $this->getMutasiData($periode, $tahun);

            if (empty($mutasiData)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Tidak ada data untuk diekspor'
                ], 404);
            }

            // Generate Excel file
            $filePath = $this->generateExcelFile($mutasiData, $periode, $tahun);

            return response()->json([
                'success' => true,
                'message' => 'File Excel berhasil dibuat',
                'file_path' => $filePath,
                'download_url' => url('storage/exports/' . basename($filePath))
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal membuat file Excel: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get periode date range
     */
    private function getPeriodeRange(string $periode, string $tahun): array
    {
        $year = intval($tahun);

        switch ($periode) {
            case 'JAN-APR':
                return [
                    'start' => Carbon::create($year, 1, 1),
                    'end' => Carbon::create($year, 4, 30)
                ];
            case 'MAY-AUG':
                return [
                    'start' => Carbon::create($year, 5, 1),
                    'end' => Carbon::create($year, 8, 31)
                ];
            case 'SEP-DEC':
                return [
                    'start' => Carbon::create($year, 9, 1),
                    'end' => Carbon::create($year, 12, 31)
                ];
            case 'Semua Periode':
            default:
                return [
                    'start' => Carbon::create($year, 1, 1),
                    'end' => Carbon::create($year, 12, 31)
                ];
        }
    }

    /**
     * Get mutasi data from database for mesin
     */
    private function getMutasiData(string $periode, string $tahun): array
    {
        // Ambil data dari tabel hi_epte sesuai periode dan tahun
        $results = DB::table('hi_epte')
            ->select([
                'itemid as kode_mesin',
                'itemname as nama_mesin',
                'unitid as sat',
                'beg_4e as saldo_awal',
                'rec_4e as pemasukan',
                'iss_4e as pengeluaran',
                'adj_4e as penyesuaian',
                'end_4e as saldo_akhir',
                'opn_4e as stock_opname',
                'selisih',
                'remark as keterangan',
                'type_ept'
            ])
            ->whereNotNull('itemid')
            ->where('itemid', '!=', '')
            ->where('periode', $periode)
            ->where('tahun', $tahun)
            ->limit(1000)
            ->get();

        $mutasiData = [];

        foreach ($results as $row) {
            $saldoAwal = is_numeric($row->saldo_awal) ? (float)$row->saldo_awal : 0.0;
            $pemasukan = is_numeric($row->pemasukan) ? (float)$row->pemasukan : 0.0;
            $pengeluaran = is_numeric($row->pengeluaran) ? (float)$row->pengeluaran : 0.0;
            $penyesuaian = is_numeric($row->penyesuaian) ? (float)$row->penyesuaian : 0.0;
            $saldoAkhir = is_numeric($row->saldo_akhir) ? (float)$row->saldo_akhir : 0.0;
            $stockOpname = is_numeric($row->stock_opname) ? (float)$row->stock_opname : 0.0;
            $selisih = is_numeric($row->selisih) ? (float)$row->selisih : ($stockOpname - $saldoAkhir);

            $mutasiData[] = [
                'kode_mesin' => trim($row->kode_mesin ?: '-'),
                'nama_mesin' => trim($row->nama_mesin ?: '-'),
                'sat' => trim($row->sat ?: '-'),
                'saldo_awal' => number_format($saldoAwal, 0, '.', ''),
                'pemasukan' => number_format($pemasukan, 0, '.', ''),
                'pengeluaran' => number_format($pengeluaran, 0, '.', ''),
                'penyesuaian' => $penyesuaian > 0 ? '+' . number_format($penyesuaian, 0, '.', '') : number_format($penyesuaian, 0, '.', ''),
                'saldo_akhir' => number_format($saldoAkhir, 0, '.', ''),
                'stock_opname' => number_format($stockOpname, 0, '.', ''),
                'selisih' => $selisih > 0 ? '+' . number_format($selisih, 0, '.', '') : number_format($selisih, 0, '.', ''),
                'keterangan' => trim($row->keterangan ?: '-'),
                'type_ept' => $row->type_ept ?? '',
                'has_penyesuaian_positif' => $penyesuaian > 0,
                'has_penyesuaian_negatif' => $penyesuaian < 0,
                'has_selisih_positif' => $selisih > 0,
                'has_selisih_negatif' => $selisih < 0,
            ];
        }

        return $mutasiData;
    }

    /**
     * Generate Excel file for mesin
     */
    private function generateExcelFile(array $data, string $periode, string $tahun): string
    {
        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        // Set title
        $sheet->setCellValue('A1', 'LAPORAN MUTASI MESIN');
        $sheet->setCellValue('A2', "Periode: $periode Tahun: $tahun");
        $sheet->mergeCells('A1:K1');
        $sheet->mergeCells('A2:K2');

        // Set headers
        $headers = [
            'A4' => 'KODE MESIN',
            'B4' => 'NAMA MESIN',
            'C4' => 'SAT',
            'D4' => 'SALDO AWAL',
            'E4' => 'PEMASUKAN',
            'F4' => 'PENGELUARAN',
            'G4' => 'PENYESUAIAN',
            'H4' => 'SALDO AKHIR',
            'I4' => 'STOCK OPNAME',
            'J4' => 'SELISIH',
            'K4' => 'KETERANGAN'
        ];

        foreach ($headers as $cell => $header) {
            $sheet->setCellValue($cell, $header);
        }

        // Add data
        $row = 5;
        foreach ($data as $item) {
            $sheet->setCellValue("A$row", $item['kode_mesin']);
            $sheet->setCellValue("B$row", $item['nama_mesin']);
            $sheet->setCellValue("C$row", $item['sat']);
            $sheet->setCellValue("D$row", $item['saldo_awal']);
            $sheet->setCellValue("E$row", $item['pemasukan']);
            $sheet->setCellValue("F$row", $item['pengeluaran']);
            $sheet->setCellValue("G$row", $item['penyesuaian']);
            $sheet->setCellValue("H$row", $item['saldo_akhir']);
            $sheet->setCellValue("I$row", $item['stock_opname']);
            $sheet->setCellValue("J$row", $item['selisih']);
            $sheet->setCellValue("K$row", $item['keterangan']);
            $row++;
        }

        // Style the headers
        $sheet->getStyle('A1:K4')->getFont()->setBold(true);
        $sheet->getStyle('A4:K4')->getFill()->setFillType(\PhpOffice\PhpSpreadsheet\Style\Fill::FILL_SOLID);
        $sheet->getStyle('A4:K4')->getFill()->getStartColor()->setRGB('E3F2FD');

        // Auto size columns
        foreach (range('A', 'K') as $col) {
            $sheet->getColumnDimension($col)->setAutoSize(true);
        }

        // Create file
        $fileName = 'mutasi_mesin_' . $periode . '_' . $tahun . '_' . date('YmdHis') . '.xlsx';
        $filePath = storage_path('app/public/exports/' . $fileName);

        // Create directory if not exists
        if (!file_exists(dirname($filePath))) {
            mkdir(dirname($filePath), 0755, true);
        }

        $writer = new Xlsx($spreadsheet);
        $writer->save($filePath);

        return $filePath;
    }
}
