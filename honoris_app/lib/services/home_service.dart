import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeService {
  static const String baseUrl = "http://127.0.0.1:8000/api";

  /// Ambil summary dashboard
  static Future<Map<String, dynamic>> fetchHomeSummary() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/dashboard/home"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data is Map<String, dynamic>) {
          return data;
        } else {
          throw Exception('Response data kosong atau format salah');
        }
      } else {
        throw Exception('Gagal mengambil data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching home summary: $e');
      rethrow;
    }
  }

  /// Ambil gallery
  static Future<List<Map<String, dynamic>>> fetchGallery() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/gallery"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load gallery');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error fetching gallery: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/dashboard/products"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load products');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error fetching products: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchTodayTransactions() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/dashboard/transactions/today"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load transactions');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error fetching transactions: $e');
      rethrow;
    }
  }
}
