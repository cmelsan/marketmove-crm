/// Servicio de Autenticación con Supabase
/// 
/// Maneja toda la lógica de autenticación:
/// - Login con email y contraseña
/// - Registro de nuevos usuarios
/// - Logout
/// - Actualización de perfil
/// - Recuperación de contraseña
/// - Login con Google

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

abstract class IAuthService {
  /// Obtener el usuario actual
  Future<AppAuthUser?> getCurrentUser();

  /// Login con email y contraseña
  Future<AppAuthUser> login(Credentials credentials);

  /// Registro con email y contraseña
  Future<AppAuthUser> register(
    Credentials credentials,
    String displayName, {
    String? phoneNumber,
    String? companyId,
  });

  /// Login con Google
  Future<AppAuthUser> loginWithGoogle();

  /// Cerrar sesión
  Future<void> logout();

  /// Enviar email de recuperación de contraseña
  Future<void> resetPassword(String email);

  /// Actualizar perfil del usuario
  Future<void> updateProfile(
    String displayName,
    String? photoUrl, {
    String? phoneNumber,
    String? companyId,
  });
}

class SupabaseAuthService implements IAuthService {
  final SupabaseClient _supabase;

  SupabaseAuthService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  @override
  Future<AppAuthUser?> getCurrentUser() async {
    try {
      final session = _supabase.auth.currentSession;
      if (session != null && session.user != null) {
        final user = session.user!;
        return _mapSupabaseUserToAppAuthUser(user);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppAuthUser> login(Credentials credentials) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: credentials.email,
        password: credentials.password,
      );

      final user = response.user;
      if (user == null) throw Exception('No se pudo obtener el usuario');

      return _mapSupabaseUserToAppAuthUser(user);
    } on AuthException catch (e) {
      throw Exception('Error de autenticación: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppAuthUser> register(
    Credentials credentials,
    String displayName, {
    String? phoneNumber,
    String? companyId,
  }) async {
    try {
      // 1. Crear usuario en auth.users
      final response = await _supabase.auth.signUp(
        email: credentials.email,
        password: credentials.password,
        data: {
          'full_name': displayName,
          'phone_number': phoneNumber,
        },
      );

      final user = response.user;
      if (user == null) throw Exception('No se pudo crear el usuario');

      // 2. Crear entrada en tabla public.users con datos adicionales
      await _supabase.from('users').insert({
        'id': user.id,
        'email': user.email,
        'full_name': displayName,
        'phone_number': phoneNumber,
        'company_id': companyId,
        'role': 'empleado', // Rol por defecto
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      return _mapSupabaseUserToAppAuthUser(user);
    } on AuthException catch (e) {
      throw Exception('Error al registrarse: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppAuthUser> loginWithGoogle() async {
    try {
      await _supabase.auth.signInWithOAuth(OAuthProvider.google);

      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No se pudo autenticar con Google');

      return _mapSupabaseUserToAppAuthUser(user);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateProfile(
    String displayName,
    String? photoUrl, {
    String? phoneNumber,
    String? companyId,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      // Actualizar en auth.users
      final authUpdates = {
        'full_name': displayName,
        if (photoUrl != null) 'avatar_url': photoUrl,
        if (phoneNumber != null) 'phone_number': phoneNumber,
      };

      await _supabase.auth.updateUser(
        UserAttributes(data: authUpdates),
      );

      // Actualizar en tabla public.users
      final userUpdates = {
        'full_name': displayName,
        if (photoUrl != null) 'avatar_url': photoUrl,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (companyId != null) 'company_id': companyId,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('users').update(userUpdates).eq('id', user.id);
    } catch (e) {
      rethrow;
    }
  }

  /// Helper: Convertir usuario de Supabase a AppAuthUser
  AppAuthUser _mapSupabaseUserToAppAuthUser(User user) {
    return AppAuthUser(
      id: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['full_name'] as String? ?? user.email?.split('@').first,
      photoUrl: user.userMetadata?['avatar_url'] as String?,
      isEmailVerified: user.emailConfirmedAt != null,
      createdAt: user.createdAt is DateTime ? user.createdAt as DateTime : DateTime.now(),
    );
  }
}
