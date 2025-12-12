import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio centralizado para todas las operaciones con Supabase
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  late SupabaseClient _client;

  /// Inicializar Supabase (llamar en main.dart)
  Future<void> initialize(String url, String anonKey) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
    _client = Supabase.instance.client;
  }

  /// Obtener cliente Supabase
  SupabaseClient get client => _client;

  // ============ VENTAS ============

  /// Obtener todas las ventas
  Future<List<Map<String, dynamic>>> getVentas() async {
    try {
      final response = await _client
          .from('ventas')
          .select()
          .order('fecha', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener ventas: $e');
      return [];
    }
  }

  /// Crear nueva venta
  Future<bool> crearVenta(Map<String, dynamic> venta) async {
    try {
      await _client.from('ventas').insert(venta);
      return true;
    } catch (e) {
      print('Error al crear venta: $e');
      return false;
    }
  }

  /// Actualizar venta
  Future<bool> actualizarVenta(String id, Map<String, dynamic> venta) async {
    try {
      await _client.from('ventas').update(venta).eq('id', id);
      return true;
    } catch (e) {
      print('Error al actualizar venta: $e');
      return false;
    }
  }

  /// Eliminar venta
  Future<bool> eliminarVenta(String id) async {
    try {
      await _client.from('ventas').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error al eliminar venta: $e');
      return false;
    }
  }

  // ============ GASTOS ============

  /// Obtener todos los gastos
  Future<List<Map<String, dynamic>>> getGastos() async {
    try {
      final response = await _client
          .from('gastos')
          .select()
          .order('fecha', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener gastos: $e');
      return [];
    }
  }

  /// Crear nuevo gasto
  Future<bool> crearGasto(Map<String, dynamic> gasto) async {
    try {
      await _client.from('gastos').insert(gasto);
      return true;
    } catch (e) {
      print('Error al crear gasto: $e');
      return false;
    }
  }

  /// Actualizar gasto
  Future<bool> actualizarGasto(String id, Map<String, dynamic> gasto) async {
    try {
      await _client.from('gastos').update(gasto).eq('id', id);
      return true;
    } catch (e) {
      print('Error al actualizar gasto: $e');
      return false;
    }
  }

  /// Eliminar gasto
  Future<bool> eliminarGasto(String id) async {
    try {
      await _client.from('gastos').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error al eliminar gasto: $e');
      return false;
    }
  }

  // ============ PRODUCTOS ============

  /// Obtener todos los productos
  Future<List<Map<String, dynamic>>> getProductos() async {
    try {
      final response = await _client
          .from('productos')
          .select()
          .order('nombre', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener productos: $e');
      return [];
    }
  }

  /// Crear nuevo producto
  Future<bool> crearProducto(Map<String, dynamic> producto) async {
    try {
      await _client.from('productos').insert(producto);
      return true;
    } catch (e) {
      print('Error al crear producto: $e');
      return false;
    }
  }

  /// Actualizar producto
  Future<bool> actualizarProducto(
      String id, Map<String, dynamic> producto) async {
    try {
      await _client.from('productos').update(producto).eq('id', id);
      return true;
    } catch (e) {
      print('Error al actualizar producto: $e');
      return false;
    }
  }

  /// Eliminar producto
  Future<bool> eliminarProducto(String id) async {
    try {
      await _client.from('productos').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error al eliminar producto: $e');
      return false;
    }
  }

  // ============ CLIENTES ============

  /// Obtener todos los clientes
  Future<List<Map<String, dynamic>>> getClientes() async {
    try {
      final response =
          await _client.from('clientes').select().order('nombre', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener clientes: $e');
      return [];
    }
  }

  // ============ REALTIME ============

  /// Suscribirse a cambios en ventas (realtime)
  RealtimeChannel subscribeToVentas(
      Function(List<Map<String, dynamic>>) onUpdate) {
    final subscription = _client.realtime.channel('public:sales');

    subscription
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'sales',
          callback: (payload) async {
            final ventas = await getVentas();
            onUpdate(ventas);
          },
        )
        .subscribe();

    return subscription;
  }

  /// Suscribirse a cambios en gastos (realtime)
  RealtimeChannel subscribeToGastos(
      Function(List<Map<String, dynamic>>) onUpdate) {
    final subscription = _client.realtime.channel('public:expenses');

    subscription
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'expenses',
          callback: (payload) async {
            final gastos = await getGastos();
            onUpdate(gastos);
          },
        )
        .subscribe();

    return subscription;
  }

  /// Suscribirse a cambios en productos (realtime)
  RealtimeChannel subscribeToProductos(
      Function(List<Map<String, dynamic>>) onUpdate) {
    final subscription = _client.realtime.channel('public:products');

    subscription
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'products',
          callback: (payload) async {
            final productos = await getProductos();
            onUpdate(productos);
          },
        )
        .subscribe();

    return subscription;
  }
}
