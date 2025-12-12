/// Servicio de Validación de Permisos
/// 
/// Valida si un usuario tiene permiso para realizar una acción
/// Basado en:
/// - Rol del usuario
/// - Permisos asignados
/// - Tabla role_permisos

import 'package:supabase_flutter/supabase_flutter.dart';

abstract class IPermissionService {
  /// Verificar si el usuario tiene un permiso específico
  Future<bool> tienePermiso(String permiso);

  /// Verificar si el usuario puede crear en una tabla
  Future<bool> puedeCrear(String tabla);

  /// Verificar si el usuario puede leer en una tabla
  Future<bool> puedeLeer(String tabla);

  /// Verificar si el usuario puede actualizar en una tabla
  Future<bool> puedeActualizar(String tabla);

  /// Verificar si el usuario puede eliminar en una tabla
  Future<bool> puedeEliminar(String tabla);

  /// Obtener rol del usuario actual
  Future<String?> obtenerRolActual();
}

class PermissionService implements IPermissionService {
  final SupabaseClient _supabase;
  final Map<String, List<String>> _permisosEnCache = {};

  PermissionService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  @override
  Future<bool> tienePermiso(String permiso) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      // Obtener rol del usuario
      final userData = await _supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      final role = userData['role'] as String?;
      if (role == null) return false;

      // SuperAdmin tiene todos los permisos
      if (role == 'superadmin') return true;

      // Obtener permisos del rol
      if (!_permisosEnCache.containsKey(role)) {
        final response = await _supabase.rpc(
          'get_permisos_por_rol',
          params: {'p_role': role},
        );

        final permisos = (response as List)
            .map((p) => p['nombre'] as String)
            .toList();
        _permisosEnCache[role] = permisos;
      }

      return _permisosEnCache[role]!.contains(permiso);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> puedeCrear(String tabla) async {
    return tienePermiso('$tabla.create');
  }

  @override
  Future<bool> puedeLeer(String tabla) async {
    return tienePermiso('$tabla.read');
  }

  @override
  Future<bool> puedeActualizar(String tabla) async {
    return tienePermiso('$tabla.update');
  }

  @override
  Future<bool> puedeEliminar(String tabla) async {
    return tienePermiso('$tabla.delete');
  }

  @override
  Future<String?> obtenerRolActual() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final userData = await _supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      return userData['role'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Limpiar caché de permisos (útil después de cambios de rol)
  void limpiarCache() {
    _permisosEnCache.clear();
  }
}

/// Extension para servicios - validar permisos antes de CRUD
extension PermissionValidation on PermissionService {
  /// Validar creación con excepción
  Future<void> validarCreacion(String tabla) async {
    if (!await puedeCrear(tabla)) {
      throw Exception('No tienes permiso para crear en $tabla');
    }
  }

  /// Validar lectura con excepción
  Future<void> validarLectura(String tabla) async {
    if (!await puedeLeer(tabla)) {
      throw Exception('No tienes permiso para ver $tabla');
    }
  }

  /// Validar actualización con excepción
  Future<void> validarActualizacion(String tabla) async {
    if (!await puedeActualizar(tabla)) {
      throw Exception('No tienes permiso para actualizar $tabla');
    }
  }

  /// Validar eliminación con excepción
  Future<void> validarEliminacion(String tabla) async {
    if (!await puedeEliminar(tabla)) {
      throw Exception('No tienes permiso para eliminar en $tabla');
    }
  }
}
