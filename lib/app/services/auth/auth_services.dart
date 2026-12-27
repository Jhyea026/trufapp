import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Login só por e-mail: vai direto para o Supabase, sem passar pelo banco
  /// para descobrir o e-mail a partir do "usuário".
  Future<void> login({required String login, required String password}) async {
    await _supabase.auth.signInWithPassword(
      email: login.trim().toLowerCase(),
      password: password,
    );
  }

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}
