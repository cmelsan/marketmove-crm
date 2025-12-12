/// Modelo de Producto
/// 
/// Estructura de datos que representa un producto en el catálogo
/// Incluye:
/// - id: Identificador único
/// - nombre: Nombre del producto
/// - descripcion: Descripción detallada
/// - precio: Precio unitario
/// - stock: Cantidad en stock
/// - categoria: Categoría del producto
/// - sku: Código único del producto
/// - imagenUrl: URL de la imagen
/// - activo: Si el producto está disponible para venta
/// - fechaCreacion: Fecha de creación
/// - fechaActualizacion: Fecha de última actualización

class Producto {
  final String id;
  final String empresaId;
  final String nombre;
  final String? descripcion;
  final double precio;
  final int stock;
  final String categoria;
  final String sku;
  final String? imagenUrl;
  final bool activo;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;

  Producto({
    required this.id,
    required this.empresaId,
    required this.nombre,
    this.descripcion,
    required this.precio,
    required this.stock,
    required this.categoria,
    required this.sku,
    this.imagenUrl,
    this.activo = true,
    required this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as String,
      empresaId: json['company_id'] as String? ?? json['empresaId'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String? ?? json['descripcion'] as String?,
      precio: (json['precio'] as num).toDouble(),
      stock: json['stock'] as int,
      categoria: json['categoria'] as String,
      sku: json['sku'] as String,
      imagenUrl: json['imagenUrl'] as String? ?? json['imagen_url'] as String?,
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.parse(json['fechaCreacion'] as String)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      fechaActualizacion: json['fechaActualizacion'] != null
          ? DateTime.parse(json['fechaActualizacion'] as String)
          : json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': empresaId,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'sku': sku,
      'imagen_url': imagenUrl,
      'activo': activo,
      'created_at': fechaCreacion.toIso8601String(),
      'updated_at': fechaActualizacion?.toIso8601String(),
    };
  }

  Producto copyWith({
    String? id,
    String? empresaId,
    String? nombre,
    String? descripcion,
    double? precio,
    int? stock,
    String? categoria,
    String? sku,
    String? imagenUrl,
    bool? activo,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Producto(
      id: id ?? this.id,
      empresaId: empresaId ?? this.empresaId,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      categoria: categoria ?? this.categoria,
      sku: sku ?? this.sku,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  /// Verificar si el stock es bajo (menos de 10)
  bool tienestockBajo() => stock < 10;

  /// Verificar si está agotado
  bool estaAgotado() => stock == 0;
}
