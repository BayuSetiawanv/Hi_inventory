<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use Carbon\Carbon;

class MutasibarangjadiController extends Controller
{
    /**
     * Get mutasi barang jadi data with filters
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'periode' => 'required|string|in:JAN-APR,MEI-AGTS,SEP-DES,Semua Periode',
                'tahun' => 'required|string|digits:4',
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

            $query = DB::table('hi_epte');

            // Filter periode sesuai frontend
            if ($periode && $periode !== 'Semua Periode') {
                $periode = strtolower(trim($periode));
                if ($periode === 'jan-apr') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['jan', 'feb', 'mar', 'apr']);
                } elseif ($periode === 'mei-agts') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['mei', 'jun', 'jul', 'agts']);
                } elseif ($periode === 'sep-des') {
                    $query->whereIn(DB::raw('LOWER(periode)'), ['sep', 'okt', 'nov', 'des']);
                } else {
                    $query->whereRaw('LOWER(TRIM(periode)) = ?', [$periode]);
                }
            }

            if ($tahun) {
                $query->where('tahun', $tahun);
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

                $saldoAwal = is_numeric($row->saldo_awal) ? (float)$row->saldo_awal : 0.0;
                $pemasukan = is_numeric($row->pemasukan) ? (float)$row->pemasukan : 0.0;
                $pengeluaran = is_numeric($row->pengeluaran) ? (float)$row->pengeluaran : 0.0;
                $saldoAkhir = is_numeric($row->saldo_akhir) ? (float)$row->saldo_akhir : 0.0;
                $penyesuaian = is_numeric($row->penyesuaian) ? (float)$row->penyesuaian : 0.0;
                $stockOpname = is_numeric($row->stock_opname) ? (float)$row->stock_opname : 0.0;
                $selisih = is_numeric($row->selisih) ? (float)$row->selisih : ($stockOpname - $saldoAkhir);

                $row->saldo_awal = number_format($saldoAwal, 2);
                $row->pemasukan = number_format($pemasukan, 2);
                $row->pengeluaran = number_format($pengeluaran, 2);
                $row->saldo_akhir = number_format($saldoAkhir, 2);
                $row->stock_opname = number_format($stockOpname, 2);

                if ($penyesuaian > 0) {
                    $row->penyesuaian = '+' . number_format($penyesuaian, 2);
                } elseif ($penyesuaian < 0) {
                    $row->penyesuaian = number_format($penyesuaian, 2);
                } else {
                    $row->penyesuaian = '0.00';
                }

                if ($selisih > 0) {
                    $row->selisih = '+' . number_format($selisih, 2);
                } elseif ($selisih < 0) {
                    $row->selisih = number_format($selisih, 2);
                } else {
                    $row->selisih = '0.00';
                }

                // Untuk frontend: penanda warna
                $row->has_penyesuaian_positif = $penyesuaian > 0;
                $row->has_penyesuaian_negatif = $penyesuaian < 0;
                $row->has_selisih_positif = $selisih > 0;
                $row->has_selisih_negatif = $selisih < 0;

                return $row;
            });

            return response()->json([
                'success' => true,
                'message' => 'Data berhasil diambil',
                'data' => $data,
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
     * Export mutasi barang jadi to Excel
     */
    public function export(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'periode' => 'required|string|in:JAN-MAR,APR-JUN,JUL-SEP,OKT-DES,Semua Periode',
                'tahun' => 'required|string|digits:4',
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
            $mutasiData = $this->getMutasiData($periodeRange['start'], $periodeRange['end']);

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
            case 'JAN-MAR':
                return [
                    'start' => Carbon::create($year, 1, 1),
                    'end' => Carbon::create($year, 3, 31)
                ];
            case 'APR-JUN':
                return [
                    'start' => Carbon::create($year, 4, 1),
                    'end' => Carbon::create($year, 6, 30)
                ];
            case 'JUL-SEP':
                return [
                    'start' => Carbon::create($year, 7, 1),
                    'end' => Carbon::create($year, 9, 30)
                ];
            case 'OKT-DES':
                return [
                    'start' => Carbon::create($year, 10, 1),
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
     * Get mutasi data from database
     */
    private function getMutasiData(Carbon $startDate, Carbon $endDate): array
    {
        // Example query - adjust table names and columns according to your database structure
        $results = DB::table('barang_jadi as bj')
            ->leftJoin('mutasi_barang_jadi as mbj', 'bj.id', '=', 'mbj.barang_jadi_id')
            ->select([
                'bj.kode_barang',
                'bj.nama_barang',
                'bj.satuan as sat',
                DB::raw('COALESCE(SUM(CASE WHEN mbj.tanggal < ? THEN mbj.saldo_awal ELSE 0 END), 0) as saldo_awal'),
                DB::raw('COALESCE(SUM(CASE WHEN mbj.tanggal BETWEEN ? AND ? AND mbj.jenis_mutasi = "masuk" THEN mbj.jumlah ELSE 0 END), 0) as pemasukan'),
                DB::raw('COALESCE(SUM(CASE WHEN mbj.tanggal BETWEEN ? AND ? AND mbj.jenis_mutasi = "keluar" THEN mbj.jumlah ELSE 0 END), 0) as pengeluaran'),
                DB::raw('COALESCE(SUM(CASE WHEN mbj.tanggal BETWEEN ? AND ? THEN mbj.penyesuaian ELSE 0 END), 0) as penyesuaian'),
                DB::raw('COALESCE(mbj.stock_opname, 0) as stock_opname'),
                DB::raw('COALESCE(mbj.keterangan, "") as keterangan')
            ])
            ->whereBetween('mbj.tanggal', [$startDate->format('Y-m-d'), $endDate->format('Y-m-d')])
            ->groupBy(['bj.id', 'bj.kode_barang', 'bj.nama_barang', 'bj.satuan', 'mbj.stock_opname', 'mbj.keterangan'])
            ->get();

        $mutasiData = [];

        foreach ($results as $row) {
            $saldoAwal = floatval($row->saldo_awal);
            $pemasukan = floatval($row->pemasukan);
            $pengeluaran = floatval($row->pengeluaran);
            $penyesuaian = floatval($row->penyesuaian);
            $stockOpname = floatval($row->stock_opname);

            $saldoAkhir = $saldoAwal + $pemasukan - $pengeluaran + $penyesuaian;
            $selisih = $stockOpname - $saldoAkhir;

            $mutasiData[] = [
                'kode_barang' => $row->kode_barang ?? '',
                'nama_barang' => $row->nama_barang ?? '',
                'sat' => $row->sat ?? '',
                'saldo_awal' => number_format($saldoAwal, 2, '.', ''),
                'pemasukan' => number_format($pemasukan, 2, '.', ''),
                'pengeluaran' => number_format($pengeluaran, 2, '.', ''),
                'penyesuaian' => number_format($penyesuaian, 2, '.', ''),
                'saldo_akhir' => number_format($saldoAkhir, 2, '.', ''),
                'stock_opname' => number_format($stockOpname, 2, '.', ''),
                'selisih' => number_format($selisih, 2, '.', ''),
                'keterangan' => $row->keterangan ?? '',
                'has_penyesuaian_positif' => $penyesuaian > 0,
                'has_penyesuaian_negatif' => $penyesuaian < 0,
                'has_selisih_positif' => $selisih > 0,
                'has_selisih_negatif' => $selisih < 0,
            ];
        }

        return $mutasiData;
    }

    /**
     * Generate Excel file
     */
    private function generateExcelFile(array $data, string $periode, string $tahun): string
    {
        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        // Set title
        $sheet->setCellValue('A1', 'LAPORAN MUTASI BARANG JADI');
        $sheet->setCellValue('A2', "Periode: $periode Tahun: $tahun");
        $sheet->mergeCells('A1:K1');
        $sheet->mergeCells('A2:K2');

        // Set headers
        $headers = [
            'A4' => 'KODE BARANG',
            'B4' => 'NAMA BARANG',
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
            $sheet->setCellValue("A$row", $item['kode_barang']);
            $sheet->setCellValue("B$row", $item['nama_barang']);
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
        $fileName = 'mutasi_barang_jadi_' . $periode . '_' . $tahun . '_' . date('YmdHis') . '.xlsx';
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

