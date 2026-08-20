import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user_model.dart';

class LoginService {
  static Future<UserModel?> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/login'),
      body: {
        'username': username,
        'password': password,
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true && data['user'] != null) {
        // --- Penanda: cek role admin atau user ---
        // Jika login sebagai admin:
        // if (data['user']['role'] == 'admin') { ... }
        // Jika login sebagai user biasa:
        // if (data['user']['role'] == 'user') { ... }
        return UserModel.fromJson(data['user']);
      }
      return null;
    }
    return null;
  }
}

// Untuk membatasi akses di UI, gunakan user.role == 'admin'
// Contoh: if (user.role != 'admin') { // blok akses upload }
