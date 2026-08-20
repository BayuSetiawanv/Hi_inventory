import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pengeluaran_barang_model.dart';

class PengeluaranBarangService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Add authorization header if needed
    // 'Authorization': 'Bearer $token',
  };

  /// Get pengeluaran barang data dengan filter
  static Future<PengeluaranBarangResponse> getPengeluaranBarang({
    String? tanggalAwal,
    String? tanggalAkhir,
    String? jenisDoc,
    String? noBC,
    String? pilihFilter,
    String? isiFilter,
  }) async {
    try {
      final request = PengeluaranBarangRequest(
        tanggalAwal: tanggalAwal,
        tanggalAkhir: tanggalAkhir,
        jenisDoc: jenisDoc,
        noBC: noBC,
        pilihFilter: pilihFilter,
        isiFilter: isiFilter,
      );

      final uri = Uri.parse('$baseUrl/pengeluaran-barang').replace(
        queryParameters: request.toQueryParams(),
      );

      print('Request URL: $uri');

      final response = await http.get(
        uri,
        headers: _headers,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return PengeluaranBarangResponse.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return PengeluaranBarangResponse(
          success: false,
          message: 'Endpoint tidak ditemukan',
          data: [],
        );
      } else if (response.statusCode == 500) {
        return PengeluaranBarangResponse(
          success: false,
          message: 'Server error: ${response.statusCode}',
          data: [],
        );
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return PengeluaranBarangResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to load data: ${response.statusCode}',
          data: [],
        );
      }
    } on http.ClientException catch (e) {
      return PengeluaranBarangResponse(
        success: false,
        message: 'Network error: $e',
        data: [],
      );
    } on FormatException catch (e) {
      return PengeluaranBarangResponse(
        success: false,
        message: 'Invalid response format: $e',
        data: [],
      );
    } catch (e) {
      return PengeluaranBarangResponse(
        success: false,
        message: 'Unexpected error: $e',
        data: [],
      );
    }
  }

  /// Export data pengeluaran barang ke Excel
  static Future<ExportPengeluaranResponse> exportToExcel({
    String? tanggalAwal,
    String? tanggalAkhir,
    String? jenisDoc,
    String? noBC,
    String? pilihFilter,
    String? isiFilter,
  }) async {
    try {
      final requestBody = {
        if (tanggalAwal != null) 'tanggal_awal': tanggalAwal,
        if (tanggalAkhir != null) 'tanggal_akhir': tanggalAkhir,
        if (jenisDoc != null) 'jenis_doc': jenisDoc,
        if (noBC != null) 'no_bc': noBC,
        if (pilihFilter != null) 'pilih_filter': pilihFilter,
        if (isiFilter != null) 'isi_filter': isiFilter,
        'format': 'excel',
      };

      final response = await http.post(
        Uri.parse('$baseUrl/pengeluaran-barang/export'),
        headers: _headers,
        body: json.encode(requestBody),
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          throw Exception('Export timeout');
        },
      );

      print('Export response status: ${response.statusCode}');
      print('Export response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ExportPengeluaranResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ExportPengeluaranResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to export: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      return ExportPengeluaranResponse(
        success: false,
        message: 'Network error: $e',
      );
    } on FormatException catch (e) {
      return ExportPengeluaranResponse(
        success: false,
        message: 'Invalid response format: $e',
      );
    } catch (e) {
      return ExportPengeluaranResponse(
        success: false,
        message: 'Export error: $e',
      );
    }
  }

  /// Test koneksi ke API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pengeluaran-barang'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }

  /// Get dropdown options
  static List<String> getJenisDocOptions() {
    return ['Semua', 'BC 2.5', 'BC 3.0', 'BC 4.1'];
  }

  static List<String> getFilterOptions() {
    return [
      'Jenis Doc',
      'No BC', 
      'Tanggal BC',
      'No DO',
      'Tanggal Proses',
      'Pembeli',
      'Kode Barang',
      'Nama Barang'
    ];
  }
}
