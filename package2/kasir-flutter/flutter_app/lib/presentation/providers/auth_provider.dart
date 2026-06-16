import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/constants/storage_constants.dart';

// Auth State
class AuthState {
  final bool isAuthenticated;
  final User? user;
  final bool isLoading;
  final String? error;

  AuthState({
    required this.isAuthenticated,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    User? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final SupabaseClient _supabase;
  final Box? _authBox;

  AuthNotifier(this._supabase, this._authBox)
      : super(AuthState(isAuthenticated: false)) {
    _checkAuthStatus();
  }

  // Check if user is already authenticated
  Future<void> _checkAuthStatus() async {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      state = AuthState(
        isAuthenticated: true,
        user: session.user,
      );
    }
  }

  // Login with email and password
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session != null) {
        // Save auth data to Hive if available
        if (_authBox != null) {
          await _authBox!.put(StorageConstants.accessTokenKey, response.session!.accessToken);
          await _authBox!.put(StorageConstants.refreshTokenKey, response.session!.refreshToken);
          await _authBox!.put(StorageConstants.userIdKey, response.user!.id);
          await _authBox!.put(StorageConstants.userEmailKey, response.user!.email);
          await _authBox!.put(
            StorageConstants.expiresAtKey,
            response.session!.expiresAt?.toString(),
          );
        }

        state = AuthState(
          isAuthenticated: true,
          user: response.user,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Login gagal. Silakan cek email atau password Anda.',
        );
      }
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Login gagal. Silakan coba lagi.',
      );
    }
  }

  // Logout
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    try {
      await _supabase.auth.signOut();

      // Clear auth data from Hive if available
      if (_authBox != null) {
        await _authBox!.clear();
      }

      state = AuthState(isAuthenticated: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Logout gagal. Silakan coba lagi.',
      );
    }
  }

  // Get access token
  String? getAccessToken() {
    if (_authBox != null) {
      return _authBox!.get(StorageConstants.accessTokenKey);
    }
    return _supabase.auth.currentSession?.accessToken;
  }

  // Refresh token
  Future<void> refreshToken() async {
    try {
      final response = await _supabase.auth.refreshSession();
      if (response.session != null && _authBox != null) {
        await _authBox!.put(StorageConstants.accessTokenKey, response.session!.accessToken);
        await _authBox!.put(StorageConstants.refreshTokenKey, response.session!.refreshToken);
      }
    } catch (e) {
      // If refresh fails, logout
      await logout();
    }
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final supabase = Supabase.instance.client;
  
  // Only use Hive on non-web platforms
  Box? authBox;
  if (!kIsWeb) {
    try {
      authBox = Hive.box(StorageConstants.authBox);
    } catch (e) {
      print('Hive box not available: $e');
    }
  }
  
  return AuthNotifier(supabase, authBox);
});
