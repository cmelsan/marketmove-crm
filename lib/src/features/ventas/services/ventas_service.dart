/// Servicio de Ventas
/// 
/// Maneja la lógica de negocio para ventas:
/// - Crear nuevas ventas
/// - Obtener lista de ventas
/// - Actualizar ventas
/// - Eliminar ventas
/// - Análisis de ventas

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

abstract class IVentasService {
  /// Obtener todas las ventas
  Future<List<Venta>> obtenerVentas();

  /// Obtener venta por ID
  Future<Venta?> obtenerVentaPorId(String id);

  /// Crear nueva venta
  Future<Venta> crearVenta(Venta venta);

  /// Actualizar venta existente
  Future<Venta> actualizarVenta(Venta venta);

  /// Eliminar venta
  Future<void> eliminarVenta(String id);

  /// Obtener total de ventas del día
  Future<double> obtenerTotalVentasDelDia();

  /// Obtener ventas por rango de fechas
  Future<List<Venta>> obtenerVentasPorFechas(DateTime inicio, DateTime fin);
}

class VentasService implements IVentasService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String tableName = 'sales';

  @override
  Future<List<Venta>> obtenerVentas() async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .order('fecha', ascending: false);
      
      return (response as List)
          .map((json) => Venta.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener ventas: ${e.message}');
    }
  }

  @override
  Future<Venta?> obtenerVentaPorId(String id) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('id', id)
          .maybeSingle();
      
      return response != null ? Venta.fromJson(response as Map<String, dynamic>) : null;
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener venta: ${e.message}');
    }
  }

  @override
  Future<Venta> crearVenta(Venta venta) async {
    try {
      final response = await _supabase
          .from(tableName)
          .insert(venta.toJson())
          .select()
          .single();
      
      return Venta.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al crear venta: ${e.message}');
    }
  }

  @override
  Future<Venta> actualizarVenta(Venta venta) async {
    try {
      final response = await _supabase
          .from(tableName)
          .update(venta.toJson())
          .eq('id', venta.id)
          .select()
          .single();
      
      return Venta.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al actualizar venta: ${e.message}');
    }
  }

  @override
  Future<void> eliminarVenta(String id) async {
    try {
      await _supabase
          .from(tableName)
          .delete()
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Error al eliminar venta: ${e.message}');
    }
  }

  @override
  Future<double> obtenerTotalVentasDelDia() async {
    try {
      final hoy = DateTime.now();
      final inicioDelDia = DateTime(hoy.year, hoy.month, hoy.day);
      final finDelDia = inicioDelDia.add(const Duration(days: 1));

      final response = await _supabase
          .from(tableName)
          .select('monto')
          .gte('fecha', inicioDelDia.toIso8601String())
          .lt('fecha', finDelDia.toIso8601String());

      double total = 0;
      for (var item in response) {
        total += (item['monto'] as num?)?.toDouble() ?? 0;
      }
      return total;
    } on PostgrestException catch (e) {
      throw Exception('Error al calcular total: ${e.message}');
    }
  }

  @override
  Future<List<Venta>> obtenerVentasPorFechas(DateTime inicio, DateTime fin) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .gte('fecha', inicio.toIso8601String())
          .lte('fecha', fin.toIso8601String())
          .order('fecha', ascending: false);
      
      return (response as List)
          .map((json) => Venta.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener ventas por fechas: ${e.message}');
    }
  }
}
