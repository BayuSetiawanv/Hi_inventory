import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthState {
  final bool isLoggedIn;
  final String? username;
  final String? role;
  AuthState({required this.isLoggedIn, this.username, this.role});
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(isLoggedIn: false)) {
    _loadLoginStatus();
  }

  Future<void> _loadLoginStatus() async {
    final user = await AuthService.getLoggedInUser();
    final role = await AuthService.getLoggedInRole();
    if (user != null) {
      state = AuthState(isLoggedIn: true, username: user, role: role);
    }
  }

  Future<void> login(String username, String role) async {
    await AuthService.saveLogin(username, role);
    state = AuthState(isLoggedIn: true, username: username, role: role);
  }

  Future<void> logout() async {
    await AuthService.clearLogin();
    state = AuthState(isLoggedIn: false);
  }

  // Ambil data admin dari backend
  Future<List<Map<String, dynamic>>?> fetchAdmins() async {
    return await AuthService.getAdmins();
  }

  // Ambil data user non-admin dari backend
  Future<List<Map<String, dynamic>>?> fetchUsers() async {
    return await AuthService.getUsers();
  }

  bool get isAdmin => state.role == 'admin';
}
