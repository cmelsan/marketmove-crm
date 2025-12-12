/// Servicio de Notificaciones y Alertas
/// 
/// Maneja notificaciones push, alertas locales y eventos importantes
/// Integrable con Firebase Cloud Messaging (FCM)

/// Tipos de notificación
enum NotificationType {
  ventaCreada,
  gastoCreado,
  productoBajoStock,
  clienteNuevo,
  permisoNegado,
  error,
  aviso,
  exito,
}

/// Prioridad de notificación
enum NotificationPriority {
  baja,
  normal,
  alta,
  urgente,
}

/// Modelo de notificación
class Notificacion {
  final String id;
  final NotificationType tipo;
  final String titulo;
  final String mensaje;
  final String? detalles;
  final NotificationPriority prioridad;
  final DateTime fecha;
  final bool leida;
  final String? usuarioId;
  final String? empresaId;
  final Map<String, dynamic>? metadatos;

  Notificacion({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    this.detalles,
    this.prioridad = NotificationPriority.normal,
    required this.fecha,
    this.leida = false,
    this.usuarioId,
    this.empresaId,
    this.metadatos,
  });

  // Convertir a JSON para almacenar en Supabase
  Map<String, dynamic> toJson() => {
    'id': id,
    'tipo': tipo.toString(),
    'titulo': titulo,
    'mensaje': mensaje,
    'detalles': detalles,
    'prioridad': prioridad.toString(),
    'fecha': fecha.toIso8601String(),
    'leida': leida,
    'usuario_id': usuarioId,
    'empresa_id': empresaId,
    'metadatos': metadatos,
  };

  // Crear desde JSON
  factory Notificacion.fromJson(Map<String, dynamic> json) => Notificacion(
    id: json['id'],
    tipo: _stringToNotificationType(json['tipo']),
    titulo: json['titulo'],
    mensaje: json['mensaje'],
    detalles: json['detalles'],
    prioridad: _stringToNotificationPriority(json['prioridad']),
    fecha: DateTime.parse(json['fecha']),
    leida: json['leida'] ?? false,
    usuarioId: json['usuario_id'],
    empresaId: json['empresa_id'],
    metadatos: json['metadatos'],
  );

  // CopyWith para actualizar
  Notificacion copyWith({
    String? id,
    NotificationType? tipo,
    String? titulo,
    String? mensaje,
    String? detalles,
    NotificationPriority? prioridad,
    DateTime? fecha,
    bool? leida,
    String? usuarioId,
    String? empresaId,
    Map<String, dynamic>? metadatos,
  }) =>
    Notificacion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      titulo: titulo ?? this.titulo,
      mensaje: mensaje ?? this.mensaje,
      detalles: detalles ?? this.detalles,
      prioridad: prioridad ?? this.prioridad,
      fecha: fecha ?? this.fecha,
      leida: leida ?? this.leida,
      usuarioId: usuarioId ?? this.usuarioId,
      empresaId: empresaId ?? this.empresaId,
      metadatos: metadatos ?? this.metadatos,
    );
}

/// Servicio de notificaciones
class NotificacionService {
  /// Genera notificación de venta creada
  static Notificacion crearNotificacionVenta(
    String ventaId,
    double monto,
    String usuarioId,
    String empresaId,
  ) =>
    Notificacion(
      id: 'venta_$ventaId',
      tipo: NotificationType.ventaCreada,
      titulo: 'Nueva Venta',
      mensaje: 'Se registró una venta de S/ ${monto.toStringAsFixed(2)}',
      detalles: 'Venta ID: $ventaId',
      prioridad: NotificationPriority.normal,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
      metadatos: {'ventaId': ventaId, 'monto': monto},
    );

  /// Genera notificación de gasto creado
  static Notificacion crearNotificacionGasto(
    String gastoId,
    double monto,
    String categoria,
    String usuarioId,
    String empresaId,
  ) =>
    Notificacion(
      id: 'gasto_$gastoId',
      tipo: NotificationType.gastoCreado,
      titulo: 'Nuevo Gasto',
      mensaje: 'Gasto registrado en "$categoria" por S/ ${monto.toStringAsFixed(2)}',
      detalles: 'Gasto ID: $gastoId',
      prioridad: NotificationPriority.normal,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
      metadatos: {'gastoId': gastoId, 'monto': monto, 'categoria': categoria},
    );

  /// Genera notificación de stock bajo
  static Notificacion crearNotificacionStockBajo(
    String productoId,
    String nombreProducto,
    int stock,
    int minimo,
    String empresaId,
  ) =>
    Notificacion(
      id: 'stock_$productoId',
      tipo: NotificationType.productoBajoStock,
      titulo: '⚠️ Stock Bajo',
      mensaje: '$nombreProducto tiene solo $stock unidades (mínimo: $minimo)',
      detalles: 'Producto ID: $productoId',
      prioridad: NotificationPriority.alta,
      fecha: DateTime.now(),
      empresaId: empresaId,
      metadatos: {'productoId': productoId, 'stock': stock, 'minimo': minimo},
    );

  /// Genera notificación de cliente nuevo
  static Notificacion crearNotificacionClienteNuevo(
    String clienteId,
    String nombreCliente,
    String usuarioId,
    String empresaId,
  ) =>
    Notificacion(
      id: 'cliente_$clienteId',
      tipo: NotificationType.clienteNuevo,
      titulo: 'Nuevo Cliente',
      mensaje: '$nombreCliente se registró en el sistema',
      detalles: 'Cliente ID: $clienteId',
      prioridad: NotificationPriority.normal,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
      metadatos: {'clienteId': clienteId, 'nombreCliente': nombreCliente},
    );

  /// Genera notificación de permiso negado
  static Notificacion crearNotificacionPermisoNegado(
    String accion,
    String recurso,
    String usuarioId,
    String empresaId,
  ) =>
    Notificacion(
      id: 'permiso_${DateTime.now().millisecondsSinceEpoch}',
      tipo: NotificationType.permisoNegado,
      titulo: '🔒 Acceso Denegado',
      mensaje: 'No tienes permisos para $accion en $recurso',
      detalles: 'Acción: $accion | Recurso: $recurso',
      prioridad: NotificationPriority.alta,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
      metadatos: {'accion': accion, 'recurso': recurso},
    );

  /// Genera notificación de error
  static Notificacion crearNotificacionError(
    String mensaje,
    String detalles,
    String? usuarioId,
    String? empresaId,
  ) =>
    Notificacion(
      id: 'error_${DateTime.now().millisecondsSinceEpoch}',
      tipo: NotificationType.error,
      titulo: '❌ Error',
      mensaje: mensaje,
      detalles: detalles,
      prioridad: NotificationPriority.urgente,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
    );

  /// Genera notificación de aviso
  static Notificacion crearNotificacionAviso(
    String titulo,
    String mensaje,
    String? detalles,
    String? usuarioId,
    String? empresaId,
  ) =>
    Notificacion(
      id: 'aviso_${DateTime.now().millisecondsSinceEpoch}',
      tipo: NotificationType.aviso,
      titulo: titulo,
      mensaje: mensaje,
      detalles: detalles,
      prioridad: NotificationPriority.normal,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
    );

  /// Genera notificación de éxito
  static Notificacion crearNotificacionExito(
    String titulo,
    String mensaje,
    String? usuarioId,
    String? empresaId,
  ) =>
    Notificacion(
      id: 'exito_${DateTime.now().millisecondsSinceEpoch}',
      tipo: NotificationType.exito,
      titulo: titulo,
      mensaje: mensaje,
      prioridad: NotificationPriority.normal,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      empresaId: empresaId,
    );
}

/// Funciones auxiliares
NotificationType _stringToNotificationType(String value) {
  switch (value) {
    case 'NotificationType.ventaCreada':
      return NotificationType.ventaCreada;
    case 'NotificationType.gastoCreado':
      return NotificationType.gastoCreado;
    case 'NotificationType.productoBajoStock':
      return NotificationType.productoBajoStock;
    case 'NotificationType.clienteNuevo':
      return NotificationType.clienteNuevo;
    case 'NotificationType.permisoNegado':
      return NotificationType.permisoNegado;
    case 'NotificationType.error':
      return NotificationType.error;
    case 'NotificationType.aviso':
      return NotificationType.aviso;
    default:
      return NotificationType.exito;
  }
}

NotificationPriority _stringToNotificationPriority(String value) {
  switch (value) {
    case 'NotificationPriority.baja':
      return NotificationPriority.baja;
    case 'NotificationPriority.alta':
      return NotificationPriority.alta;
    case 'NotificationPriority.urgente':
      return NotificationPriority.urgente;
    default:
      return NotificationPriority.normal;
  }
}

/// Ejemplo de uso:
///
/// ```dart
/// // Crear y mostrar notificación de venta
/// final notificacion = NotificacionService.crearNotificacionVenta(
///   ventaId,
///   1500.00,
///   usuarioId,
///   empresaId,
/// );
///
/// // Guardar en Supabase
/// await supabase.from('notificaciones').insert(notificacion.toJson());
///
/// // Mostrar SnackBar
/// ScaffoldMessenger.of(context).showSnackBar(
///   SnackBar(content: Text(notificacion.titulo)),
/// );
/// ```
