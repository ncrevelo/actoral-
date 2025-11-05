import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio de autenticación con Supabase
class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  /// Obtener usuario actual
  User? get currentUser => _supabase.auth.currentUser;

  /// Stream de cambios de autenticación
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// Registrar nuevo usuario con email y contraseña
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Iniciar sesión con email y contraseña
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Enviar email de recuperación de contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  /// Reenviar email de confirmación
  Future<void> resendConfirmationEmail(String email) async {
    try {
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Verificar si el usuario está autenticado
  bool get isAuthenticated => _supabase.auth.currentUser != null;

  /// Obtener ID del usuario actual
  String? get userId => _supabase.auth.currentUser?.id;

  /// Obtener email del usuario actual
  String? get userEmail => _supabase.auth.currentUser?.email;
}
