/// Repositorio de Autenticación
/// 
/// Capa de acceso a datos para autenticación
/// Abstrae la lógica de acceso a datos (Firebase, API REST, etc.)

import '../services/services.dart';
import '../models/models.dart';

abstract class IAuthRepository {
  /// Obtener el usuario actual autenticado
  Future<AppAuthUser?> getCurrentUser();

  /// Login con email y contraseña
  Future<AppAuthUser> login(Credentials credentials);

  /// Registro de nuevo usuario
  Future<AppAuthUser> register(Credentials credentials, String displayName);

  /// Login con Google
  Future<AppAuthUser> loginWithGoogle();

  /// Cerrar sesión
  Future<void> logout();

  /// Recuperar contraseña
  Future<void> resetPassword(String email);

  /// Actualizar perfil
  Future<void> updateProfile(String displayName, String? photoUrl);
}

class AuthRepository implements IAuthRepository {
  final IAuthService _authService;

  AuthRepository({required IAuthService authService})
      : _authService = authService;

  @override
  Future<AppAuthUser?> getCurrentUser() {
    return _authService.getCurrentUser();
  }

  @override
  Future<AppAuthUser> login(Credentials credentials) {
    return _authService.login(credentials);
  }

  @override
  Future<AppAuthUser> register(Credentials credentials, String displayName) {
    return _authService.register(credentials, displayName);
  }

  @override
  Future<AppAuthUser> loginWithGoogle() {
    return _authService.loginWithGoogle();
  }

  @override
  Future<void> logout() {
    return _authService.logout();
  }

  @override
  Future<void> resetPassword(String email) {
    return _authService.resetPassword(email);
  }

  @override
  Future<void> updateProfile(String displayName, String? photoUrl) {
    return _authService.updateProfile(displayName, photoUrl);
  }
}
