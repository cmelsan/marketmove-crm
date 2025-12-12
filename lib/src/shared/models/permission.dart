/// Modelo de Permiso
/// 
/// Representa los permisos individuales en la aplicación
/// Los permisos se agrupan por categoría: VENTAS, GASTOS, PRODUCTOS, USUARIOS, REPORTES

class Permission {
  final int id;
  final String nombre;
  final String? descripcion;
  final String categoria;
  final DateTime createdAt;

  const Permission({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.categoria,
    required this.createdAt,
  });

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      categoria: json['categoria'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Categorías de permisos
  static const String ventas = 'VENTAS';
  static const String gastos = 'GASTOS';
  static const String productos = 'PRODUCTOS';
  static const String usuarios = 'USUARIOS';
  static const String reportes = 'REPORTES';

  static const List<String> categoriasDisponibles = [ventas, gastos, productos, usuarios, reportes];

  /// Permisos predefinidos
  static const String ventasCrear = 'ventas.crear';
  static const String ventasVer = 'ventas.ver';
  static const String ventasEditar = 'ventas.editar';
  static const String ventasEliminar = 'ventas.eliminar';

  static const String gastosCrear = 'gastos.crear';
  static const String gastosVer = 'gastos.ver';
  static const String gastosEditar = 'gastos.editar';
  static const String gastosEliminar = 'gastos.eliminar';

  static const String productosCrear = 'productos.crear';
  static const String productosVer = 'productos.ver';
  static const String productosEditar = 'productos.editar';
  static const String productosEliminar = 'productos.eliminar';

  static const String usuariosCrear = 'usuarios.crear';
  static const String usuariosVer = 'usuarios.ver';
  static const String usuariosEditar = 'usuarios.editar';
  static const String usuariosEliminar = 'usuarios.eliminar';

  static const String reportesVer = 'reportes.ver';
  static const String reportesExportar = 'reportes.exportar';
}
