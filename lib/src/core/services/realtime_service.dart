/// Servicio de Streams en Tiempo Real
/// 
/// Proporciona actualizaciones en vivo usando Supabase Realtime
/// Cada cambio en la BD se refleja automáticamente en la UI

import 'package:supabase_flutter/supabase_flutter.dart';

/// Stream de ventas en tiempo real
class VentasRealtimeService {
  final SupabaseClient _supabase;

  VentasRealtimeService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Escuchar cambios en ventas de la empresa
  Stream<List<Map<String, dynamic>>> obtenerVentasEnVivo(String companyId) {
    return _supabase
        .from('sales')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }

  /// Escuchar cambios en una venta específica
  Stream<Map<String, dynamic>?> obtenerVentaEnVivo(String ventaId) {
    return _supabase
        .from('sales')
        .stream(primaryKey: ['id'])
        .eq('id', ventaId)
        .map((data) => data.isNotEmpty ? data.first : null);
  }
}

/// Stream de gastos en tiempo real
class GastosRealtimeService {
  final SupabaseClient _supabase;

  GastosRealtimeService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Escuchar cambios en gastos de la empresa
  Stream<List<Map<String, dynamic>>> obtenerGastosEnVivo(String companyId) {
    return _supabase
        .from('expenses')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }

  /// Escuchar cambios en un gasto específico
  Stream<Map<String, dynamic>?> obtenerGastoEnVivo(String gastoId) {
    return _supabase
        .from('expenses')
        .stream(primaryKey: ['id'])
        .eq('id', gastoId)
        .map((data) => data.isNotEmpty ? data.first : null);
  }
}

/// Stream de productos en tiempo real
class ProductosRealtimeService {
  final SupabaseClient _supabase;

  ProductosRealtimeService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Escuchar cambios en productos de la empresa
  Stream<List<Map<String, dynamic>>> obtenerProductosEnVivo(String companyId) {
    return _supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .map((data) => List<Map<String, dynamic>>.from(data)
            .where((p) => p['company_id'] == companyId && p['activo'] == true)
            .toList());
  }

  /// Escuchar cambios en un producto específico
  Stream<Map<String, dynamic>?> obtenerProductoEnVivo(String productoId) {
    return _supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('id', productoId)
        .map((data) => data.isNotEmpty ? data.first : null);
  }

  /// Escuchar cambios en stock (alertas)
  Stream<List<Map<String, dynamic>>> obtenerProductosStockBajoEnVivo(
    String companyId, {
    int minimo = 10,
  }) {
    return _supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .map((data) => List<Map<String, dynamic>>.from(data)
            .where((p) =>
                p['company_id'] == companyId &&
                p['activo'] == true &&
                (p['stock'] ?? 0) <= minimo)
            .toList());
  }
}

/// Stream de clientes en tiempo real
class ClientesRealtimeService {
  final SupabaseClient _supabase;

  ClientesRealtimeService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Escuchar cambios en clientes de la empresa
  Stream<List<Map<String, dynamic>>> obtenerClientesEnVivo(String companyId) {
    return _supabase
        .from('customers')
        .stream(primaryKey: ['id'])
        .map((data) => List<Map<String, dynamic>>.from(data)
            .where((c) => c['company_id'] == companyId)
            .toList());
  }

  /// Escuchar cambios en un cliente específico
  Stream<Map<String, dynamic>?> obtenerClienteEnVivo(String clienteId) {
    return _supabase
        .from('customers')
        .stream(primaryKey: ['id'])
        .eq('id', clienteId)
        .map((data) => data.isNotEmpty ? data.first : null);
  }
}

/// Stream de auditoría en tiempo real
class AuditoriaRealtimeService {
  final SupabaseClient _supabase;

  AuditoriaRealtimeService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Escuchar cambios en auditoría de la empresa
  Stream<List<Map<String, dynamic>>> obtenerAuditoriaEnVivo(String companyId) {
    return _supabase
        .from('audit_logs')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .order('created_at', ascending: false)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }

  /// Escuchar cambios específicos en una tabla
  Stream<List<Map<String, dynamic>>> obtenerCambiosEnTabla(
    String companyId,
    String tabla,
  ) {
    return _supabase
        .from('audit_logs')
        .stream(primaryKey: ['id'])
        .map((data) => List<Map<String, dynamic>>.from(data)
            .where((a) =>
                a['company_id'] == companyId &&
                a['tabla'] == tabla)
            .toList()
            ..sort((a, b) => (b['created_at'] ?? '')
                .toString()
                .compareTo((a['created_at'] ?? '').toString())));
  }
}

/// Ejemplo de uso en Riverpod:
///
/// ```dart
/// final ventasStreamProvider = StreamProvider.family<
///   List<Venta>,
///   String
/// >((ref, companyId) {
///   final service = VentasRealtimeService();
///   return service
///       .obtenerVentasEnVivo(companyId)
///       .map((data) => data.map((v) => Venta.fromJson(v)).toList());
/// });
///
/// // En la UI:
/// final ventas = ref.watch(ventasStreamProvider(companyId));
/// ```
