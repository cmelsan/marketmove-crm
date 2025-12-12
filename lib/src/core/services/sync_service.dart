/// Servicio de Sincronización Offline
/// 
/// Permite que la app funcione sin conexión y sincronice cuando se reconecte
/// Usa una BD local (sqflite) para almacenar datos temporalmente

// ignore: avoid_print

/// Modelo para cola de sincronización
class SyncItem {
  final String id;
  final String tabla;
  final String operacion; // 'insert', 'update', 'delete'
  final Map<String, dynamic> datos;
  final DateTime creado;
  bool sincronizado;

  SyncItem({
    required this.id,
    required this.tabla,
    required this.operacion,
    required this.datos,
    required this.creado,
    this.sincronizado = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'tabla': tabla,
    'operacion': operacion,
    'datos': datos,
    'creado': creado.toIso8601String(),
    'sincronizado': sincronizado,
  };

  factory SyncItem.fromJson(Map<String, dynamic> json) => SyncItem(
    id: json['id'],
    tabla: json['tabla'],
    operacion: json['operacion'],
    datos: json['datos'],
    creado: DateTime.parse(json['creado']),
    sincronizado: json['sincronizado'] ?? false,
  );
}

/// Servicio de sincronización offline
class SyncService {
  // En producción, esto usaría sqflite o similar
  final List<SyncItem> _queueLocal = [];
  bool _isOnline = true;
  int _retryCount = 0;
  static const int _maxRetries = 3;

  /// Agregar item a la cola de sincronización
  void agregarAQueue(
    String tabla,
    String operacion,
    Map<String, dynamic> datos,
  ) {
    final id = '${tabla}_${DateTime.now().millisecondsSinceEpoch}';
    _queueLocal.add(
      SyncItem(
        id: id,
        tabla: tabla,
        operacion: operacion,
        datos: datos,
        creado: DateTime.now(),
      ),
    );
  }

  /// Obtener todos los items pendientes de sincronización
  List<SyncItem> obtenerItemsPendientes() {
    return _queueLocal.where((item) => !item.sincronizado).toList();
  }

  /// Obtener cantidad de items pendientes
  int obtenerCantidadPendientes() {
    return obtenerItemsPendientes().length;
  }

  /// Sincronizar datos pendientes
  Future<void> sincronizar() async {
    if (!_isOnline) {
      // ignore: avoid_print
      print('❌ No hay conexión a internet. Reintentando...');
      return;
    }

    final pendientes = obtenerItemsPendientes();
    if (pendientes.isEmpty) {
      // ignore: avoid_print
      print('✅ No hay datos pendientes de sincronizar');
      return;
    }

    // ignore: avoid_print
    print('🔄 Sincronizando ${pendientes.length} items...');

    for (final item in pendientes) {
      try {
        await _sincronizarItem(item);
        item.sincronizado = true;
        _retryCount = 0;
        // ignore: avoid_print
        print('✅ Sincronizado: ${item.id}');
      } catch (e) {
        _retryCount++;
        if (_retryCount >= _maxRetries) {
          // ignore: avoid_print
          print('❌ Error sincronizando ${item.id}: $e');
          _isOnline = false;
        }
        rethrow;
      }
    }

    // ignore: avoid_print
    print('✅ Sincronización completada');
  }

  /// Sincronizar un item específico
  Future<void> _sincronizarItem(SyncItem item) async {
    // Simular llamada a API/Supabase
    await Future.delayed(Duration(milliseconds: 500));

    switch (item.operacion) {
      case 'insert':
        // ignore: avoid_print
        print('➕ Insert: ${item.tabla}');
      case 'update':
        // ignore: avoid_print
        print('✏️ Update: ${item.tabla}');
      case 'delete':
        // ignore: avoid_print
        print('🗑️ Delete: ${item.tabla}');
    }
  }

  /// Marcar como online/offline
  void setOnlineStatus(bool isOnline) {
    _isOnline = isOnline;
    if (isOnline) {
      // ignore: avoid_print
      print('📡 Online - Sincronizando...');
      sincronizar();
    } else {
      // ignore: avoid_print
      print('📵 Offline - Cambios guardados localmente');
    }
  }

  /// Limpiar items sincronizados
  void limpiarSincronizados() {
    _queueLocal.removeWhere((item) => item.sincronizado);
  }

  /// Obtener estado de sincronización
  Map<String, dynamic> obtenerEstado() => {
    'pendientes': obtenerCantidadPendientes(),
    'sincronizados': _queueLocal.where((i) => i.sincronizado).length,
    'total': _queueLocal.length,
    'isOnline': _isOnline,
    'retryCount': _retryCount,
  };
}

/// Estrategia de sincronización basada en tiempo
class SyncStrategyPorTiempo {
  final SyncService _service;
  DateTime? _ultimaSincronizacion;
  final Duration _intervalo;

  SyncStrategyPorTiempo(
    this._service, {
    Duration intervalo = const Duration(minutes: 5),
  }) : _intervalo = intervalo;

  /// Iniciar sincronización periódica
  Future<void> iniciar() async {
    // ignore: avoid_print
    print('⏱️ Sincronización periódica iniciada cada ${_intervalo.inSeconds}s');
    while (true) {
      await Future.delayed(_intervalo);
      if (_deberiasSincronizar()) {
        await _service.sincronizar();
        _ultimaSincronizacion = DateTime.now();
      }
    }
  }

  bool _deberiasSincronizar() {
    if (_ultimaSincronizacion == null) return true;
    return DateTime.now().difference(_ultimaSincronizacion!).compareTo(_intervalo) >= 0;
  }
}

/// Estrategia de sincronización basada en eventos
class SyncStrategyPorEventos {
  final SyncService _service;
  int _umbralEventos = 5;
  int _eventosActuales = 0;

  SyncStrategyPorEventos(this._service, {int umbral = 5})
    : _umbralEventos = umbral;

  /// Registrar evento y sincronizar si se alcanza el umbral
  Future<void> registrarEvento() async {
    _eventosActuales++;
    // ignore: avoid_print
    print('📊 Evento registrado ($_eventosActuales/$_umbralEventos)');

    if (_eventosActuales >= _umbralEventos) {
      // ignore: avoid_print
      print('🔄 Umbral alcanzado - Sincronizando...');
      await _service.sincronizar();
      _eventosActuales = 0;
    }
  }
}

/// Monitor de conexión
class MonitorConexion {
  final SyncService _service;
  bool _ultimoEstado = true;

  MonitorConexion(this._service);

  /// Simular cambio de conexión (en producción usaría connectivity_plus)
  void cambiarConexion(bool isOnline) {
    if (isOnline != _ultimoEstado) {
      _ultimoEstado = isOnline;
      _service.setOnlineStatus(isOnline);
    }
  }

  /// Obtener estado actual
  bool obtenerEstadoActual() => _ultimoEstado;
}

/// Ejemplo de uso:
///
/// ```dart
/// // Inicializar servicio
/// final syncService = SyncService();
/// final monitor = MonitorConexion(syncService);
/// final strategyTiempo = SyncStrategyPorTiempo(syncService);
/// final strategyEventos = SyncStrategyPorEventos(syncService);
///
/// // Agregar datos a la cola cuando se crea una venta
/// syncService.agregarAQueue('sales', 'insert', {
///   'producto_id': '123',
///   'cantidad': 5,
///   'monto': 150.00,
/// });
///
/// // Monitorear conexión (integrar con connectivity_plus)
/// monitor.cambiarConexion(true); // Online
/// monitor.cambiarConexion(false); // Offline
///
/// // Sincronizar manualmente
/// await syncService.sincronizar();
///
/// // Ver estado
/// print(syncService.obtenerEstado());
/// // Output: {
/// //   'pendientes': 0,
/// //   'sincronizados': 1,
/// //   'total': 1,
/// //   'isOnline': true,
/// //   'retryCount': 0
/// // }
/// ```
