import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mutasi_barang_jadi_model.dart';

class MutasiBarangJadiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Add authorization header if needed
    // 'Authorization': 'Bearer $token',
  };

  /// Get mutasi barang jadi data dengan filter periode dan tahun
  static Future<MutasiBarangJadiResponse> getMutasiBarangJadi({
    required String periode,
    required String tahun,
  }) async {
    try {
      final queryParams = <String, String>{
        'periode': periode,
        'tahun': tahun,
      };

      final uri = Uri.parse('$baseUrl/mutasibarangjadi').replace(
        queryParameters: queryParams,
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
        return MutasiBarangJadiResponse.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return MutasiBarangJadiResponse(
          success: false,
          message: 'Endpoint tidak ditemukan',
          data: [],
        );
      } else if (response.statusCode == 500) {
        return MutasiBarangJadiResponse(
          success: false,
          message: 'Server error: ${response.statusCode}',
          data: [],
        );
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return MutasiBarangJadiResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to load data: ${response.statusCode}',
          data: [],
        );
      }
    } on http.ClientException catch (e) {
      return MutasiBarangJadiResponse(
        success: false,
        message: 'Network error: $e',
        data: [],
      );
    } on FormatException catch (e) {
      return MutasiBarangJadiResponse(
        success: false,
        message: 'Invalid response format: $e',
        data: [],
      );
    } catch (e) {
      return MutasiBarangJadiResponse(
        success: false,
        message: 'Unexpected error: $e',
        data: [],
      );
    }
  }

  /// Export data mutasi barang jadi ke Excel
  static Future<ExportBarangJadiResponse> exportToExcel({
    required String periode,
    required String tahun,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mutasibarangjadi/export'),
        headers: _headers,
        body: json.encode({
          'periode': periode,
          'tahun': tahun,
          'format': 'excel',
        }),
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
        return ExportBarangJadiResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ExportBarangJadiResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to export: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      return ExportBarangJadiResponse(
        success: false,
        message: 'Network error: $e',
      );
    } on FormatException catch (e) {
      return ExportBarangJadiResponse(
        success: false,
        message: 'Invalid response format: $e',
      );
    } catch (e) {
      return ExportBarangJadiResponse(
        success: false,
        message: 'Export error: $e',
      );
    }
  }

  /// Test koneksi ke API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mutasibarangjadi?periode=JAN-MAR&tahun=2024'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }

  /// Get available periods
  static List<String> getAvailablePeriods() {
    return [
      'JAN-MAR',
      'APR-JUN', 
      'JUL-SEP',
      'OKT-DES',
      'Semua Periode'
    ];
  }

  /// Get available years (current year ± 5 years)
  static List<String> getAvailableYears() {
    final currentYear = DateTime.now().year;
    return List.generate(11, (index) {
      return (currentYear - 5 + index).toString();
    });
  }
}
