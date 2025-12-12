/// Modelo de Gasto
/// 
/// Estructura de datos que representa un gasto registrado
/// Incluye:
/// - id: Identificador único
/// - usuarioId: ID del usuario que registró el gasto
/// - monto: Cantidad del gasto
/// - gastoCategoria: Categoría del gasto (suministros, servicios, etc)
/// - cantidad: Cantidad de items (opcional)
/// - metodoPago: Método de pago utilizado
/// - descripcion: Descripción del gasto
/// - fecha: Fecha del gasto
/// - comprobanteUrl: URL del comprobante (factura, recibo)
/// - notas: Notas adicionales

class Gasto {
  final String id;
  final String usuarioId;
  final double monto;
  final String gastoCategoria;
  final int? cantidad;
  final String metodoPago;
  final String descripcion;
  final DateTime fecha;
  final String? comprobanteUrl;
  final String? notas;

  Gasto({
    required this.id,
    required this.usuarioId,
    required this.monto,
    required this.gastoCategoria,
    this.cantidad,
    required this.metodoPago,
    required this.descripcion,
    required this.fecha,
    this.comprobanteUrl,
    this.notas,
  });

  factory Gasto.fromJson(Map<String, dynamic> json) {
    return Gasto(
      id: json['id'] as String,
      usuarioId: json['usuarioId'] as String? ?? json['user_id'] as String,
      monto: (json['monto'] as num).toDouble(),
      gastoCategoria: json['gastoCategoria'] as String? ?? json['categoria'] as String,
      cantidad: json['cantidad'] as int?,
      metodoPago: json['metodoPago'] as String? ?? json['metodo_pago'] as String,
      descripcion: json['descripcion'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      comprobanteUrl: json['comprobanteUrl'] as String? ?? json['comprobante_url'] as String?,
      notas: json['notas'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': usuarioId,
      'monto': monto,
      'categoria': gastoCategoria,
      'cantidad': cantidad,
      'metodo_pago': metodoPago,
      'descripcion': descripcion,
      'fecha': fecha.toIso8601String(),
      'comprobante_url': comprobanteUrl,
      'notas': notas,
    };
  }

  Gasto copyWith({
    String? id,
    String? usuarioId,
    double? monto,
    String? gastoCategoria,
    int? cantidad,
    String? metodoPago,
    String? descripcion,
    DateTime? fecha,
    String? comprobanteUrl,
    String? notas,
  }) {
    return Gasto(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      monto: monto ?? this.monto,
      gastoCategoria: gastoCategoria ?? this.gastoCategoria,
      cantidad: cantidad ?? this.cantidad,
      metodoPago: metodoPago ?? this.metodoPago,
      descripcion: descripcion ?? this.descripcion,
      fecha: fecha ?? this.fecha,
      comprobanteUrl: comprobanteUrl ?? this.comprobanteUrl,
      notas: notas ?? this.notas,
    );
  }
}
