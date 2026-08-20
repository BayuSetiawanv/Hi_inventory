import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pemasukan_barang_model.dart';

class PemasukanBarangService {
  static const String baseUrl = "http://127.0.0.1:8000/api/pemasukan";
  static Future<List<PemasukanBarang>> fetchAll({
    String? tanggalAwal,
    String? tanggalAkhir,
  }) async {
    final url = Uri.parse('http://127.0.0.1:8000/api/pemasukan');
    Map<String, String> params = {};
    if (tanggalAwal != null && tanggalAkhir != null) {
      params['tanggal_awal'] = tanggalAwal;
      params['tanggal_akhir'] = tanggalAkhir;
    }
    final response = await http.get(url.replace(queryParameters: params.isEmpty ? null : params));

    print('API Response status: ${response.statusCode}');
    print('API Response body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonMap = json.decode(response.body);
      if (jsonMap['success'] == true && jsonMap['data'] is List) {
        final List<dynamic> dataList = jsonMap['data'];
        return dataList.map((e) => PemasukanBarang.fromJson(e)).toList();
      } else {
        throw Exception('Data tidak ditemukan');
      }
    } else {
      throw Exception('Failed to load data');
    }
  }
}
