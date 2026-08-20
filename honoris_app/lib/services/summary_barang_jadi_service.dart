import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/summary_barang_jadi_model.dart';

class SummaryBarangJadiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Add authorization header if needed
    // 'Authorization': 'Bearer $token',
  };

  /// Get summary barang jadi data dengan filter
  static Future<SummaryBarangJadiResponse> getSummaryBarangJadi({
    required String tanggalAwal,
    required String tanggalAkhir,
    String? filter,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final request = SummaryBarangJadiRequest(
        tanggalAwal: tanggalAwal,
        tanggalAkhir: tanggalAkhir,
        filter: filter,
        page: page,
        perPage: perPage,
      );

      final uri = Uri.parse('$baseUrl/summary-barang-jadi').replace(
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
        return SummaryBarangJadiResponse.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return SummaryBarangJadiResponse(
          success: false,
          message: 'Endpoint tidak ditemukan',
          data: [],
        );
      } else if (response.statusCode == 500) {
        return SummaryBarangJadiResponse(
          success: false,
          message: 'Server error: ${response.statusCode}',
          data: [],
        );
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return SummaryBarangJadiResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to load data: ${response.statusCode}',
          data: [],
          totalItems: jsonData['total_items'] ?? jsonData['totalRecords'] ?? jsonData['total_records'],
          currentPage: jsonData['current_page'],
          totalPages: jsonData['total_pages'],
        );
      }
    } on http.ClientException catch (e) {
      return SummaryBarangJadiResponse(
        success: false,
        message: 'Network error: $e',
        data: [],
      );
    } on FormatException catch (e) {
      return SummaryBarangJadiResponse(
        success: false,
        message: 'Invalid response format: $e',
        data: [],
      );
    } catch (e) {
      return SummaryBarangJadiResponse(
        success: false,
        message: 'Unexpected error: $e',
        data: [],
      );
    }
  }

  /// Export summary barang jadi ke Excel
  static Future<ExportBarangJadiSummaryResponse> exportToExcel({
    required String tanggalAwal,
    required String tanggalAkhir,
    String? filter,
  }) async {
    try {
      final requestBody = {
        'tanggal_awal': tanggalAwal,
        'tanggal_akhir': tanggalAkhir,
        if (filter != null && filter.isNotEmpty) 'filter': filter,
        'format': 'excel',
      };

      final response = await http.post(
        Uri.parse('$baseUrl/summary-barang-jadi/export'),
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
        return ExportBarangJadiSummaryResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ExportBarangJadiSummaryResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to export: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      return ExportBarangJadiSummaryResponse(
        success: false,
        message: 'Network error: $e',
      );
    } on FormatException catch (e) {
      return ExportBarangJadiSummaryResponse(
        success: false,
        message: 'Invalid response format: $e',
      );
    } catch (e) {
      return ExportBarangJadiSummaryResponse(
        success: false,
        message: 'Export error: $e',
      );
    }
  }

  /// Test koneksi ke API
  static Future<bool> testConnection() async {
    try {
      final today = DateTime.now();
      final monthAgo = today.subtract(const Duration(days: 30));
      
      final response = await http.get(
        Uri.parse('$baseUrl/summary-barang-jadi?tanggal_awal=${formatDateForAPI(monthAgo)}&tanggal_akhir=${formatDateForAPI(today)}'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }

  /// Format date for API
  static String formatDateForAPI(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
