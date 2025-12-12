/// Modelo de Venta
/// 
/// Estructura de datos que representa una venta realizada
/// Incluye:
/// - id: Identificador único
/// - usuarioId: ID del usuario que realizó la venta
/// - productoId: ID del producto vendido
/// - monto: Cantidad total de la venta
/// - cantidad: Cantidad de items vendidos
/// - metodoPago: Método de pago utilizado
/// - descripcion: Descripción de la venta
/// - fecha: Fecha de la venta
/// - estado: Estado de la venta (pendiente, completada, cancelada)
/// - clienteId: ID del cliente (opcional)
/// - notas: Notas adicionales

class Venta {
  final String id;
  final String usuarioId;
  final String productoId;
  final double monto;
  final int cantidad;
  final String metodoPago;
  final String descripcion;
  final DateTime fecha;
  final String estado;
  final String? clienteId;
  final String? notas;

  Venta({
    required this.id,
    required this.usuarioId,
    required this.productoId,
    required this.monto,
    required this.cantidad,
    required this.metodoPago,
    required this.descripcion,
    required this.fecha,
    required this.estado,
    this.clienteId,
    this.notas,
  });

  /// Convertir desde JSON
  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      id: json['id'] as String,
      usuarioId: json['usuarioId'] as String? ?? json['user_id'] as String,
      productoId: json['productoId'] as String? ?? json['product_id'] as String,
      monto: (json['monto'] as num).toDouble(),
      cantidad: json['cantidad'] as int,
      metodoPago: json['metodoPago'] as String? ?? json['metodo_pago'] as String,
      descripcion: json['descripcion'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      estado: json['estado'] as String? ?? 'completada',
      clienteId: json['clienteId'] as String? ?? json['cliente_id'] as String?,
      notas: json['notas'] as String?,
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': usuarioId,
      'product_id': productoId,
      'monto': monto,
      'cantidad': cantidad,
      'metodo_pago': metodoPago,
      'descripcion': descripcion,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
      'cliente_id': clienteId,
      'notas': notas,
    };
  }

  /// Copiar con cambios
  Venta copyWith({
    String? id,
    String? usuarioId,
    String? productoId,
    double? monto,
    int? cantidad,
    String? metodoPago,
    String? descripcion,
    DateTime? fecha,
    String? estado,
    String? clienteId,
    String? notas,
  }) {
    return Venta(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      productoId: productoId ?? this.productoId,
      monto: monto ?? this.monto,
      cantidad: cantidad ?? this.cantidad,
      metodoPago: metodoPago ?? this.metodoPago,
      descripcion: descripcion ?? this.descripcion,
      fecha: fecha ?? this.fecha,
      estado: estado ?? this.estado,
      clienteId: clienteId ?? this.clienteId,
      notas: notas ?? this.notas,
    );
  }
}
