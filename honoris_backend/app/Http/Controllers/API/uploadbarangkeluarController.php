<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Storage;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\IOFactory;
use Carbon\Carbon;

class UploadbarangkeluarController extends Controller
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
     * Upload Excel file
     */
    public function upload(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'file' => 'required|file|mimes:xlsx,xls|max:10240',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error: ' . $validator->errors()->first()
                ], 400);
            }

            $file = $request->file('file');
            
            $result = $this->processExcelFile($file);

            if ($result['success']) {
                return response()->json([
                    'success' => true,
                    'message' => "File berhasil diupload. {$result['imported']} data diimport, {$result['errors']} error.",
                    'imported_count' => $result['imported'],
                    'error_count' => $result['errors'],
                    'error_details' => $result['error_details'] ?? []
                ]);
            } else {
                return response()->json([
                    'success' => false,
                    'message' => $result['message']
                ], 400);
            }

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengupload file: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Clear all uploaded data
     */
    public function clear(): JsonResponse
    {
        try {
            $deleted = DB::table('dosales_upl')->delete();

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
     * Download Excel template
     */
    public function template(): JsonResponse
    {
        try {
            $filePath = $this->generateTemplate();

            return response()->json([
                'success' => true,
                'message' => 'Template berhasil dibuat',
                'download_url' => url('storage/templates/' . basename($filePath)),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal membuat template: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get upload data with pagination
     */
    private function getUploadData($page = 1, $perPage = 10): array
    {
        $query = DB::table('dosales_upl')
            ->select([
                'nfile',
                'hi_jnsbcdoc',
                'hi_bcnum',
                'hi_bcdate',
                'salesid',
                'packingslipid',
                'customer',
                'custname',
                'hidate',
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
        $totalPages = max(1, ceil($total / $perPage));

        $offset = ($page - 1) * $perPage;
        $results = $query->offset($offset)->limit($perPage)->orderBy('hidate', 'desc')->get();

        $uploadData = [];

        foreach ($results as $row) {
            $uploadData[] = [
                'nfile' => $row->nfile ?? '',
                'hi_jnsbcdoc' => $row->hi_jnsbcdoc ?? '',
                'hi_bcnum' => $row->hi_bcnum ?? '',
                'hi_bcdate' => $row->hi_bcdate ?? '',
                'salesid' => $row->salesid ?? '',
                'packingslipid' => $row->packingslipid ?? '',
                'customer' => $row->customer ?? '',
                'custname' => $row->custname ?? '',
                'hidate' => $row->hidate ?? '',
                'itemid' => $row->itemid ?? '',
                'itemname' => $row->itemname ?? '',
                'unitid' => $row->unitid ?? '',
                // langsung cast ke numeric agar API tidak kirim string ke Flutter
                'qty' => (float) $row->qty ?? 0,
                'amount' => (float) $row->amount ?? 0,
                'currencycode' => $row->currencycode ?? '',
                'userupld' => $row->userupld ?? '',
                'tanggalupld' => $row->tanggalupld ?? '',
                'typmodul' => $row->typmodul ?? '',
                'hi_nokontrak' => $row->hi_nokontrak ?? '',
            ];
        }

        return [
            'data' => $uploadData,
            'total' => $total,
            'total_pages' => $totalPages
        ];
    }

    /**
     * Process Excel file
     */
    private function processExcelFile($file): array
    {
        try {
            $spreadsheet = IOFactory::load($file->getPathname());
            $worksheet = $spreadsheet->getActiveSheet();
            $rows = $worksheet->toArray();

            if (empty($rows)) {
                return [
                    'success' => false,
                    'message' => 'File Excel kosong'
                ];
            }

            $headers = array_shift($rows);

            $imported = 0;
            $errors = 0;
            $errorDetails = [];

            foreach ($rows as $index => $row) {
                try {
                    if (empty(array_filter($row))) {
                        continue;
                    }

                    $data = [
                        'nfile' => $row[0] ?? '',
                        'hi_jnsbcdoc' => $row[1] ?? '',
                        'hi_bcnum' => $row[2] ?? '',
                        'hi_bcdate' => $this->formatDate($row[3] ?? ''),
                        'salesid' => $row[4] ?? '',
                        'packingslipid' => $row[5] ?? '',
                        'customer' => $row[6] ?? '',
                        'custname' => $row[7] ?? '',
                        'hidate' => $this->formatDate($row[8] ?? ''),
                        'itemid' => $row[9] ?? '',
                        'itemname' => $row[10] ?? '',
                        'unitid' => $row[11] ?? '',
                        'qty' => (float) ($row[12] ?? 0),
                        'amount' => (float) ($row[13] ?? 0),
                        'currencycode' => $row[14] ?? '',
                        'userupld' => $row[15] ?? '',
                        'tanggalupld' => $row[16] ?? '',
                        'typmodul' => $row[17] ?? '',
                        'hi_nokontrak' => $row[18] ?? '',
                    ];

                    DB::table('dosales_upl')->insert($data);
                    $imported++;

                } catch (\Exception $e) {
                    $errors++;
                    $errorDetails[] = "Row " . ($index + 2) . ": " . $e->getMessage();
                }
            }

            return [
                'success' => true,
                'imported' => $imported,
                'errors' => $errors,
                'error_details' => $errorDetails
            ];

        } catch (\Exception $e) {
            return [
                'success' => false,
                'message' => 'Error processing Excel file: ' . $e->getMessage()
            ];
        }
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

    /**
     * Generate Excel template
     */
    private function generateTemplate(): string
    {
        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        $headers = [
            'NoFile',
            'JENIS DOC',
            'NO BC',
            'TANGGAL BC',
            'NO SALES',
            'PACKINGSLIP',
            'PEMBELI',
            'NAMA PEMBELI',
            'TANGGAL',
            'KODE BARANG',
            'NAMA BARANG',
            'SAT',
            'JUMLAH',
            'NILAI BARANG',
            'CURR'
        ];

        $column = 'A';
        foreach ($headers as $header) {
            $sheet->setCellValue($column . '1', $header);
            $column++;
        }

        $sheet->getStyle('A1:O1')->getFont()->setBold(true);
        $sheet->getStyle('A1:O1')->getFill()->setFillType(\PhpOffice\PhpSpreadsheet\Style\Fill::FILL_SOLID)
              ->getStartColor()->setRGB('E3F2FD');

        foreach (range('A', 'O') as $col) {
            $sheet->getColumnDimension($col)->setAutoSize(true);
        }

        $fileName = 'template_upload_barang_keluar_' . date('YmdHis') . '.xlsx';
        $filePath = storage_path('app/public/templates/' . $fileName);

        if (!file_exists(dirname($filePath))) {
            mkdir(dirname($filePath), 0755, true);
        }

        $writer = new Xlsx($spreadsheet);
        $writer->save($filePath);

        return $filePath;
    }
}
