import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mutasi_mesin_model.dart';

class MutasiMesinService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Add authorization header if needed
    // 'Authorization': 'Bearer $token',
  };

  /// Get mutasi mesin data dengan filter periode dan tahun
  static Future<MutasiMesinResponse> getMutasiMesin({
    required String periode,
    required String tahun,
  }) async {
    try {
      final queryParams = <String, String>{
        'periode': periode,
        'tahun': tahun,
      };

      final uri = Uri.parse('$baseUrl/mutasimesin').replace(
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
        return MutasiMesinResponse.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return MutasiMesinResponse(
          success: false,
          message: 'Endpoint tidak ditemukan',
          data: [],
        );
      } else if (response.statusCode == 500) {
        return MutasiMesinResponse(
          success: false,
          message: 'Server error: ${response.statusCode}',
          data: [],
        );
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return MutasiMesinResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to load data: ${response.statusCode}',
          data: [],
        );
      }
    } on http.ClientException catch (e) {
      return MutasiMesinResponse(
        success: false,
        message: 'Network error: $e',
        data: [],
      );
    } on FormatException catch (e) {
      return MutasiMesinResponse(
        success: false,
        message: 'Invalid response format: $e',
        data: [],
      );
    } catch (e) {
      return MutasiMesinResponse(
        success: false,
        message: 'Unexpected error: $e',
        data: [],
      );
    }
  }

  /// Export data mutasi mesin ke Excel
  static Future<ExportMesinResponse> exportToExcel({
    required String periode,
    required String tahun,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mutasimesin/export'),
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
        return ExportMesinResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ExportMesinResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to export: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      return ExportMesinResponse(
        success: false,
        message: 'Network error: $e',
      );
    } on FormatException catch (e) {
      return ExportMesinResponse(
        success: false,
        message: 'Invalid response format: $e',
      );
    } catch (e) {
      return ExportMesinResponse(
        success: false,
        message: 'Export error: $e',
      );
    }
  }

  /// Test koneksi ke API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mutasimesin'),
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
      'JAN-APR',
      'MAY-AUG',
      'SEP-DEC',
      'Semua Periode'
    ];
  }

  /// Get available years (start from 2014)
  static List<String> getAvailableYears() {
    final startYear = 2014;
    final currentYear = DateTime.now().year;
    return List.generate(currentYear - startYear + 1, (index) {
      return (startYear + index).toString();
    });
  }
}
