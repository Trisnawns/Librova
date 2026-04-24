import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _client = Supabase.instance.client;

  // ✅ LOGIN
  Future<AuthResponse> login(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ✅ REGISTER
  Future<AuthResponse> register(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  // ✅ LOGOUT
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  // ✅ GET CURRENT USER
  User? get currentUser => _client.auth.currentUser;

  // ✅ AUTH STATE CHANGES
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}