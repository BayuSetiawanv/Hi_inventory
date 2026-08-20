import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mutasi_bahan_baku.dart';
import 'package:logger/logger.dart'; 



class MutasiBahanBakuService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Get mutasi bahan baku data with filters
  static Future<MutasiBahanBakuResponse> getMutasiBahanBaku({
    required String periode,
    required String tahun,
  }) async {
final Logger _logger = Logger();
try {
  final response = await http.get(
    Uri.parse('$baseUrl/mutasi-bahan-baku?periode=$periode&tahun=$tahun'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  _logger.i('Request URL: $baseUrl/mutasi-bahan-baku?periode=$periode&tahun=$tahun');
  _logger.i('Response Status: ${response.statusCode}');
  _logger.d('Response Body: ${response.body}');

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = json.decode(response.body);
    return MutasiBahanBakuResponse.fromJson(jsonData);
  } else {
    return MutasiBahanBakuResponse(
      success: false,
      message: 'Failed to load data: ${response.statusCode}',
      data: [],
    );
  }
} catch (e) {
  _logger.e('Error in getMutasiBahanBaku: $e');
  return MutasiBahanBakuResponse(
    success: false,
    message: 'Error: $e',
    data: [],
  );
}
  }

  // Export to Excel
  static Future<Map<String, dynamic>> exportToExcel({
    required String periode,
    required String tahun,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mutasi-bahan-baku/export'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'periode': periode,
          'tahun': tahun,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return {
          'success': true,
          'message': jsonData['message'] ?? 'Export berhasil',
          'download_url': jsonData['download_url'] ?? '',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to export: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}

