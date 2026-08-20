import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/upload_barang_masuk_model.dart';

class UploadBarangMasukService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/upload-barang-masuk';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Add authorization header if needed
    // 'Authorization': 'Bearer $token',
  };

  /// Get uploaded data dengan pagination
  static Future<UploadBarangMasukResponse> getUploadedData({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      final uri = Uri.parse('$baseUrl/upload-barang-masuk').replace(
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
        return UploadBarangMasukResponse.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return UploadBarangMasukResponse(
          success: false,
          message: 'Endpoint tidak ditemukan',
          data: [],
        );
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return UploadBarangMasukResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to load data: ${response.statusCode}',
          data: [],
        );
      }
    } on http.ClientException catch (e) {
      return UploadBarangMasukResponse(
        success: false,
        message: 'Network error: $e',
        data: [],
      );
    } on FormatException catch (e) {
      return UploadBarangMasukResponse(
        success: false,
        message: 'Invalid response format: $e',
        data: [],
      );
    } catch (e) {
      return UploadBarangMasukResponse(
        success: false,
        message: 'Unexpected error: $e',
        data: [],
      );
    }
  }

  /// Upload Excel file
  static Future<FileUploadResponse> uploadExcelFile(File file) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload-barang-masuk/upload'),
      );

      // Add authorization header if needed
      // request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add file
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
        ),
      );

      print('Uploading file: ${file.path}');

      final streamedResponse = await request.send().timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          throw Exception('Upload timeout');
        },
      );

      final response = await http.Response.fromStream(streamedResponse);

      print('Upload response status: ${response.statusCode}');
      print('Upload response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return FileUploadResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return FileUploadResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to upload: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      return FileUploadResponse(
        success: false,
        message: 'Network error: $e',
      );
    } on FormatException catch (e) {
      return FileUploadResponse(
        success: false,
        message: 'Invalid response format: $e',
      );
    } catch (e) {
      return FileUploadResponse(
        success: false,
        message: 'Upload error: $e',
      );
    }
  }

  /// Remove all uploaded data
  static Future<Map<String, dynamic>> removeAllData() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/upload-barang-masuk/clear'),
        headers: _headers,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      print('Remove response status: ${response.statusCode}');
      print('Remove response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return {
          'success': jsonData['success'] ?? true,
          'message': jsonData['message'] ?? 'Data berhasil dihapus',
        };
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return {
          'success': false,
          'message': jsonData['message'] ?? 'Failed to remove data: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Download template Excel file
  static Future<TemplateDownloadResponse> downloadTemplate() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/upload-barang-masuk/template'),
        headers: _headers,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      print('Template response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return TemplateDownloadResponse.fromJson(jsonData);
      } else {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return TemplateDownloadResponse(
          success: false,
          message: jsonData['message'] ?? 'Failed to download template: ${response.statusCode}',
        );
      }
    } catch (e) {
      return TemplateDownloadResponse(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Test koneksi ke API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/upload-barang-masuk'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }
}
