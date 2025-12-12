/// Modelo de Auditoría
/// 
/// Registra todos los cambios realizados en la base de datos
/// Cada acción (crear, actualizar, eliminar) genera un registro de auditoría

class AuditLog {
  final int id;
  final String userId;
  final String accion; // 'CREATE', 'UPDATE', 'DELETE'
  final String tabla; // Tabla afectada: 'sales', 'expenses', 'products', etc
  final int registroId; // ID del registro afectado
  final Map<String, dynamic>? cambios; // Cambios realizados (antes y después para UPDATE)
  final String? ipAddress;
  final DateTime createdAt;

  const AuditLog({
    required this.id,
    required this.userId,
    required this.accion,
    required this.tabla,
    required this.registroId,
    this.cambios,
    this.ipAddress,
    required this.createdAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      accion: json['accion'] as String,
      tabla: json['tabla'] as String,
      registroId: json['registro_id'] as int,
      cambios: json['cambios'] as Map<String, dynamic>?,
      ipAddress: json['ip_address'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'accion': accion,
      'tabla': tabla,
      'registro_id': registroId,
      'cambios': cambios,
      'ip_address': ipAddress,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Acciones disponibles
  static const String crear = 'CREATE';
  static const String actualizar = 'UPDATE';
  static const String eliminar = 'DELETE';

  static const List<String> accionesDisponibles = [crear, actualizar, eliminar];

  /// Tablas que se auditan
  static const String tablaSales = 'sales';
  static const String tablaExpenses = 'expenses';
  static const String tablaProducts = 'products';
  static const String tablaUsers = 'users';
  static const String tablaCustomers = 'customers';

  /// Descripción legible de la acción
  String get descripcionAccion {
    switch (accion) {
      case crear:
        return 'Creado';
      case actualizar:
        return 'Actualizado';
      case eliminar:
        return 'Eliminado';
      default:
        return accion;
    }
  }

  /// Descripción legible de la tabla
  String get descripcionTabla {
    switch (tabla) {
      case tablaSales:
        return 'Venta';
      case tablaExpenses:
        return 'Gasto';
      case tablaProducts:
        return 'Producto';
      case tablaUsers:
        return 'Usuario';
      case tablaCustomers:
        return 'Cliente';
      default:
        return tabla;
    }
  }
}
