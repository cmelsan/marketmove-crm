/// Providers de Autenticación con Riverpod
/// 
/// Gestiona el estado global de autenticación con Supabase

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/auth.dart';

// Proveedor del cliente Supabase
final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Proveedor del servicio de autenticación
final authServiceProvider = Provider<IAuthService>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return SupabaseAuthService(supabase: supabase);
});

// Proveedor del repositorio de autenticación
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepository(authService: authService);
});

// Proveedor del usuario autenticado (StreamProvider para escuchar cambios)
final userAuthStateProvider = StreamProvider<AppAuthUser?>((ref) async* {
  final supabase = ref.watch(supabaseProvider);
  
  // Escuchar cambios en el estado de autenticación
  await for (final state in supabase.auth.onAuthStateChange) {
    final session = state.session;
    
    if (session != null && session.user != null) {
      final user = session.user!;
      yield AppAuthUser(
        id: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['full_name'] as String? ?? user.email?.split('@').first,
        photoUrl: user.userMetadata?['avatar_url'] as String?,
        isEmailVerified: user.emailConfirmedAt != null,
        createdAt: user.createdAt is DateTime ? user.createdAt as DateTime : DateTime.now(),
      );
    } else {
      yield null;
    }
  }
});

// Proveedor para login
final loginProvider = FutureProvider.autoDispose.family<AppAuthUser, Credentials>((ref, credentials) async {
  final repository = ref.watch(authRepositoryProvider);
  return repository.login(credentials);
});

// Proveedor para registro
final registerProvider = FutureProvider.autoDispose.family<AppAuthUser, (Credentials, String)>((ref, params) async {
  final repository = ref.watch(authRepositoryProvider);
  final (credentials, displayName) = params;
  return repository.register(credentials, displayName);
});

// Proveedor para logout
final logoutProvider = FutureProvider.autoDispose<void>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  await supabase.auth.signOut();
});

// Proveedor del rol del usuario actual
final userRoleProvider = FutureProvider<String?>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = supabase.auth.currentUser;
  
  if (user == null) return null;
  
  try {
    final userData = await supabase
        .from('users')
        .select('role')
        .eq('id', user.id)
        .single()
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () => throw Exception('Timeout al obtener rol'),
        );
    
    return userData['role'] as String?;
  } catch (e) {
    print('Error obtaining user role: $e');
    // Retornar null en vez de lanzar excepción
    return null;
  }
});

