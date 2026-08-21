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
use phpoffice\phpspreadsheet\PhpSpreadsheet;
use PhpOffice\PhpSpreadsheet\Style\Fill;
use PhpOffice\PhpSpreadsheet\Style\Alignment;
use PhpOffice\PhpSpreadsheet\Style\Border;


     class MutasibarangsisaController extends Controller
     {
    /**
     * Get mutasi barang sisa data with filters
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

            // Get periode range
            $periodeRange = $this->getPeriodeRange($periode, $tahun);

            // Query mutasi barang sisa data
            $mutasiData = $this->getMutasiData($periodeRange['start'], $periodeRange['end']);

            return response()->json([
                'success' => true,
                'message' => 'Data berhasil diambil',
                'data' => $mutasiData,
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
     * Export mutasi barang sisa to Excel
     */
    public function export(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'periode' => 'required|string|in:JAN-APR,MEI-AGTS,SEP-DES,Semua Periode',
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
            case 'JAN-APR':
                return [
                    'start' => Carbon::create($year, 1, 1),
                    'end' => Carbon::create($year, 4, 30)
                ];
            case 'MEI-AGTS':
                return [
                    'start' => Carbon::create($year, 5, 1),
                    'end' => Carbon::create($year, 8, 31)
                ];
            case 'SEP-DES':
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
     * Get mutasi data from database for barang sisa
     */
    private function getMutasiData(Carbon $startDate, Carbon $endDate): array
    {
        // Ambil data dari tabel bc_scrap sesuai periode dan tahun
        $results = DB::table('bc_scrap')
            ->select([
                'itemid',
                'itemname',
                'unitid',
                'warehouse',
                'tanggal',
                'qty',
                'transtype',
                'refid'
            ])
            ->whereBetween('tanggal', [$startDate->format('Y-m-d'), $endDate->format('Y-m-d')])
            ->orderBy('tanggal', 'desc')
            ->get();

        $mutasiData = [];

        foreach ($results as $row) {
            // Mapping field
            $kodeBarang = $row->itemid ?? '';
            $namaBarang = $row->itemname ?? '';
            $sat = $row->unitid ?? '';
            $saldoAwal = 0; // Default, bisa diisi jika ada logika saldo awal
            $pemasukan = ($row->transtype == 6) ? floatval($row->qty) : 0; // contoh: masuk
            $pengeluaran = ($row->transtype == 4) ? floatval($row->qty) : 0; // contoh: keluar
            $penyesuaian = 0; // Default
            $saldoAkhir = $saldoAwal + $pemasukan - $pengeluaran + $penyesuaian;
            $stockOpname = 0; // Default
            $selisih = $stockOpname - $saldoAkhir;
            $keterangan = $row->warehouse ?? '';

            $mutasiData[] = [
                'kode_barang' => $kodeBarang,
                'nama_barang' => $namaBarang,
                'sat' => $sat,
                'saldo_awal' => number_format($saldoAwal, 2, '.', ''),
                'pemasukan' => number_format($pemasukan, 2, '.', ''),
                'pengeluaran' => number_format($pengeluaran, 2, '.', ''),
                'penyesuaian' => number_format($penyesuaian, 2, '.', ''),
                'saldo_akhir' => number_format($saldoAkhir, 2, '.', ''),
                'stock_opname' => number_format($stockOpname, 2, '.', ''),
                'selisih' => number_format($selisih, 2, '.', ''),
                'keterangan' => $keterangan,
                'has_penyesuaian_positif' => $penyesuaian > 0,
                'has_penyesuaian_negatif' => $penyesuaian < 0,
                'has_selisih_positif' => $selisih > 0,
                'has_selisih_negatif' => $selisih < 0,
            ];
        }

        return $mutasiData;
    }

    /**
     * Generate Excel file for barang sisa
     */
    private function generateExcelFile(array $data, string $periode, string $tahun): string
    {
        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        // Set title
        $sheet->setCellValue('A1', 'LAPORAN MUTASI BARANG SISA');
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
        $fileName = 'mutasi_barang_sisa_' . $periode . '_' . $tahun . '_' . date('YmdHis') . '.xlsx';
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
