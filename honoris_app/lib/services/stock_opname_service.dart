import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stockopnm_model.dart';

class StockOpnameService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<List<StockOpname>?> fetchAll({
    int? bulan,
    int? tahun,
    String? noBeritaAcara,
  }) async {
    try {
      final Map<String, String> queryParams = {};
      
      if (bulan != null) queryParams['bulan'] = bulan.toString();
      if (tahun != null) queryParams['tahun'] = tahun.toString();
      if (noBeritaAcara != null && noBeritaAcara.isNotEmpty) {
        queryParams['noBeritaAcara'] = noBeritaAcara;
      }
      
      final uri = Uri.parse('$baseUrl/stockopname').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      print('API URL: $uri'); // Debug log
      
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));
      
      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
          final List<dynamic> dataList = jsonResponse['data'];
          return dataList.map((json) => StockOpname.fromJson(json)).toList();
        } else {
          throw Exception('API response indicates failure: ${jsonResponse['message'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Error in fetchAll: $e'); // Debug log
      rethrow;
    }
  }
}