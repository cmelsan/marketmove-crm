/// Modelo de Rol
/// 
/// Representa los roles disponibles en la aplicación
/// Roles predefinidos: superadmin, owner, gerente, empleado

class Role {
  final int id;
  final String nombre;
  final String? descripcion;
  final DateTime createdAt;

  const Role({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.createdAt,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Roles predefinidos
  static const String superadmin = 'superadmin';
  static const String owner = 'owner';
  static const String empleado = 'empleado';

  static const List<String> rolesDisponibles = [superadmin, owner, empleado];
}
