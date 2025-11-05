import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/remote/auth_service.dart';

// Provider del servicio de autenticación
// IMPORTANT: AutoDispose ensures a fresh instance on each invalidation
final authServiceProvider = Provider.autoDispose<AuthService>((ref) {
  // Create a fresh AuthService instance with the current Supabase client
  return AuthService(Supabase.instance.client);
});

// Provider para el estado de autenticación (Stream basado)
// Este provider se basa directamente en Supabase, no en otras providers
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Provider para obtener el usuario actual
// Este provider se refresca cada vez que se accede a él (sin cache)
final currentUserProvider = Provider.autoDispose<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  // Forzar lectura directa de Supabase, sin cache
  return authService.currentUser;
});

// Provider para verificar si está autenticado
final isAuthenticatedProvider = Provider.autoDispose<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser != null;
});

// Provider para obtener el email del usuario
final userEmailProvider = Provider.autoDispose<String?>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.email;
});

// Notifier para forzar reconstrucción del app
class AuthRefreshNotifier extends StateNotifier<int> {
  AuthRefreshNotifier() : super(0);

  void refresh() {
    state++;
  }
}

final authRefreshProvider =
    StateNotifierProvider<AuthRefreshNotifier, int>((ref) {
  return AuthRefreshNotifier();
});
