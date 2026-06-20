import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(
    String email,
    String password, {
    String? fullName,
  }) async {
    if (_supabase.auth.currentUser != null) {
      await _supabase.auth.signOut();
    }
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: (fullName != null && fullName.trim().isNotEmpty)
          ? {'full_name': fullName.trim()}
          : null,
    );
    if (response.session == null && response.user != null) {
      throw Exception(
        'Akun dibuat! Cek email ${response.user!.email} untuk konfirmasi sebelum login.',
      );
    }
    return response;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// Terjemahkan pesan error Supabase Auth ke bahasa Indonesia.
  static String friendlyError(Object e) {
    final raw = e.toString();
    if (raw.contains('Invalid login credentials') ||
        raw.contains('invalid_credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (raw.contains('Email not confirmed') ||
        raw.contains('email_not_confirmed')) {
      return 'Email belum dikonfirmasi. Cek inbox kamu.';
    }
    if (raw.contains('over_email_send_rate_limit') ||
        raw.contains('rate limit')) {
      return 'Terlalu banyak permintaan. Tunggu beberapa menit lalu coba lagi.';
    }
    if (raw.contains('User already registered') ||
        raw.contains('user_already_exists') ||
        raw.contains('already been registered')) {
      return 'Email ini sudah terdaftar. Silakan login atau gunakan email lain.';
    }
    if (raw.contains('Password should be at least')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    if (raw.contains('Unable to validate email address') ||
        raw.contains('invalid email')) {
      return 'Format email tidak valid.';
    }
    if (raw.contains('Network') || raw.contains('SocketException')) {
      return 'Tidak ada koneksi internet. Periksa jaringanmu.';
    }
    // Hapus prefix Exception: agar lebih bersih.
    return raw.replaceFirst('Exception: ', '');
  }
}
