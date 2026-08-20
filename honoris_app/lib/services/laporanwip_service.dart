import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/laporanwip_model.dart';

class LaporanWipService {
  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<List<LaporanWip>> fetchAll({int? bulan, int? tahun}) async {
    final uri = Uri.parse('http://127.0.0.1:8000/api/laporanwip')
      .replace(queryParameters: {
        if (bulan != null) 'bulan': bulan.toString(),
        if (tahun != null) 'tahun': tahun.toString(),
      });

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final List data = body['data'] ?? [];
      return data.map((e) => LaporanWip.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load laporan WIP');
    }
  }
}
