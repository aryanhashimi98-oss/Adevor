import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication service using Supabase Auth
class AuthService {
  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (e) {
      return null;
    }
  }

  /// Get current session
  Session? get currentSession => _supabase?.auth.currentSession;

  /// Get current user
  User? get currentUser => _supabase?.auth.currentUser;

  /// Stream of auth state changes
  Stream<AuthState> get authStateChanges {
    if (_supabase == null) {
      // Return a stream that immediately emits a state with no session
      return Stream.value(AuthState(
        AuthChangeEvent.initialSession,
        null,
      ));
    }
    return _supabase!.auth.onAuthStateChange;
  }

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (_supabase == null) {
      throw StateError('Supabase not initialized');
    }
    final response = await _supabase!.auth.signUp(
      email: email,
      password: password,
      data: {
        if (fullName != null) 'full_name': fullName,
      },
    );
    return response;
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    if (_supabase == null) {
      throw StateError('Supabase not initialized');
    }
    final response = await _supabase!.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  /// Sign in with Google OAuth
  Future<bool> signInWithGoogle() async {
    if (_supabase == null) {
      return false;
    }
    try {
      await _supabase!.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: '${Uri.base.origin}/auth/callback',
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    if (_supabase == null) return;
    await _supabase!.auth.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    if (_supabase == null) {
      throw StateError('Supabase not initialized');
    }
    await _supabase!.auth.resetPasswordForEmail(email);
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    if (_supabase == null) {
      throw StateError('Supabase not initialized');
    }
    await _supabase!.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}

