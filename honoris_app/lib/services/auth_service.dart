import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _keyUsername = 'logged_in_username';
  static const String _keyRole = 'logged_in_role';
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Simpan username dan role ke SharedPreferences
        if (data != null && data['role'] != null && data['user'] != null) {
          await saveLogin(data['user']['username'], data['role']); // role bisa 'admin' atau 'user'
        }
        return data;
      } else {
        print('Login gagal: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
      return null;
    }
  }

  static Future<void> saveLogin(String username, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyRole, role);
  }

  static Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  static Future<String?> getLoggedInRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRole);
  }

  static Future<void> clearLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyRole);
  }

  // Ambil data admin dari backend (via login endpoint)
  static Future<List<Map<String, dynamic>>?> getAdmins({String? username, String? password}) async {
    try {
      // Gunakan login untuk ambil data admins
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username ?? '',
          'password': password ?? '',
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['admins'] != null) {
          return List<Map<String, dynamic>>.from(data['admins']); // hanya admin
        }
        return null;
      } else {
        print('Gagal mengambil data admin: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
      return null;
    }
  }

  // Ambil data user non-admin dari backend (via login endpoint)
  static Future<List<Map<String, dynamic>>?> getUsers({String? username, String? password}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username ?? '',
          'password': password ?? '',
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['users'] != null) {
          return List<Map<String, dynamic>>.from(data['users']); // hanya user biasa
        }
        return null;
      } else {
        print('Gagal mengambil data user: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
      return null;
    }
  }

  // Ambil data epte dari backend (via login endpoint)
  static Future<List<Map<String, dynamic>>?> getEpteUsers({String? username, String? password}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username ?? '',
          'password': password ?? '',
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['epte_users'] != null) {
          return List<Map<String, dynamic>>.from(data['epte_users']);
        }
        return null;
      } else {
        print('Gagal mengambil data epte: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
      return null;
    }
  }
}
