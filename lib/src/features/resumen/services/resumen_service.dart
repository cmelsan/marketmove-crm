/// Servicio de Resumen y Estadísticas del Dashboard
/// 
/// Proporciona:
/// - Estadísticas del día (ventas, gastos, ganancias)
/// - Datos mensuales para gráficos
/// - Alertas de stock bajo
/// - Reportes generales

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

abstract class IResumenService {
  /// Obtener estadísticas del día
  Future<DashboardStats> obtenerEstadisticas();

  /// Obtener ventas diarias del mes para gráficos
  Future<List<Map<String, dynamic>>> obtenerDatosGrafico(String tipo);

  /// Obtener productos con stock bajo
  Future<List<Map<String, dynamic>>> obtenerProductosConStockBajo();

  /// Obtener ganancias en un rango de fechas
  Future<double> obtenerGananciasEnRango(DateTime desde, DateTime hasta);
}

class ResumenService implements IResumenService {
  final SupabaseClient _supabase;

  ResumenService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  @override
  Future<DashboardStats> obtenerEstadisticas() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      // Obtener company_id del usuario
      final userData = await _supabase
          .from('users')
          .select('company_id')
          .eq('id', user.id)
          .single();

      final companyId = userData['company_id'] as String?;
      if (companyId == null) throw Exception('Usuario sin empresa asignada');

      final today = DateTime.now();
      final formattedDate =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // Obtener ventas del día
      final ventasResponse = await _supabase
          .from('sales')
          .select()
          .eq('fecha', formattedDate)
          .eq('company_id', companyId);

      final ventasDelDia = List<Map<String, dynamic>>.from(ventasResponse);
      final ventasTotales = ventasDelDia.fold<double>(
          0, (sum, v) => sum + ((v['monto'] as num?)?.toDouble() ?? 0));
      final productosVendidos = ventasDelDia.length;

      // Obtener gastos del día
      final gastosResponse = await _supabase
          .from('expenses')
          .select()
          .eq('fecha', formattedDate)
          .eq('company_id', companyId);

      final gastosDelDia = List<Map<String, dynamic>>.from(gastosResponse);
      final gastosTotales = gastosDelDia.fold<double>(
          0, (sum, g) => sum + ((g['monto'] as num?)?.toDouble() ?? 0));
      final gastosRegistrados = gastosDelDia.length;

      // Calcular ganancias
      final ganancias = ventasTotales - gastosTotales;

      return DashboardStats(
        totalVentas: ventasTotales,
        totalGastos: gastosTotales,
        ganancia: ganancias,
        productosEnStock: productosVendidos,
        usuariosActivos: 1,
        ultimaActualizacion: today,
      );
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener estadísticas: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> obtenerDatosGrafico(String tipo) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      final userData = await _supabase
          .from('users')
          .select('company_id')
          .eq('id', user.id)
          .single();

      final companyId = userData['company_id'] as String?;
      if (companyId == null) throw Exception('Usuario sin empresa asignada');

      final now = DateTime.now();
      final desdeStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
      final hastaStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${DateTime(now.year, now.month + 1, 0).day}';

      if (tipo == 'ventas') {
        final response = await _supabase
            .from('sales')
            .select('fecha, monto')
            .eq('company_id', companyId)
            .filter('fecha', 'gte', desdeStr)
            .filter('fecha', 'lte', hastaStr);

        // Agrupar por fecha
        final ventasPorFecha = <String, double>{};
        for (final venta in response as List) {
          final fecha = venta['fecha'] as String;
          final monto = (venta['monto'] as num?)?.toDouble() ?? 0;
          ventasPorFecha[fecha] = (ventasPorFecha[fecha] ?? 0) + monto;
        }

        return ventasPorFecha.entries
            .map((e) => {'fecha': e.key, 'monto': e.value})
            .toList();
      } else if (tipo == 'gastos') {
        final response = await _supabase
            .from('expenses')
            .select('fecha, monto')
            .eq('company_id', companyId)
            .filter('fecha', 'gte', desdeStr)
            .filter('fecha', 'lte', hastaStr);

        // Agrupar por fecha
        final gastosPorFecha = <String, double>{};
        for (final gasto in response as List) {
          final fecha = gasto['fecha'] as String;
          final monto = (gasto['monto'] as num?)?.toDouble() ?? 0;
          gastosPorFecha[fecha] = (gastosPorFecha[fecha] ?? 0) + monto;
        }

        return gastosPorFecha.entries
            .map((e) => {'fecha': e.key, 'monto': e.value})
            .toList();
      }

      return [];
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener datos gráfico: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> obtenerProductosConStockBajo() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      final userData = await _supabase
          .from('users')
          .select('company_id')
          .eq('id', user.id)
          .single();

      final companyId = userData['company_id'] as String?;
      if (companyId == null) throw Exception('Usuario sin empresa asignada');

      const minimo = 10;
      final response = await _supabase
          .from('products')
          .select()
          .eq('company_id', companyId)
          .filter('stock', 'lte', minimo)
          .eq('activo', true);

      return List<Map<String, dynamic>>.from(response);
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener productos con stock bajo: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<double> obtenerGananciasEnRango(DateTime desde, DateTime hasta) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      final userData = await _supabase
          .from('users')
          .select('company_id')
          .eq('id', user.id)
          .single();

      final companyId = userData['company_id'] as String?;
      if (companyId == null) throw Exception('Usuario sin empresa asignada');

      final desdeStr =
          '${desde.year}-${desde.month.toString().padLeft(2, '0')}-${desde.day.toString().padLeft(2, '0')}';
      final hastaStr =
          '${hasta.year}-${hasta.month.toString().padLeft(2, '0')}-${hasta.day.toString().padLeft(2, '0')}';

      // Ventas en rango
      final ventasResponse = await _supabase
          .from('sales')
          .select('monto')
          .eq('company_id', companyId)
          .filter('fecha', 'gte', desdeStr)
          .filter('fecha', 'lte', hastaStr);

      final ventasTotales = (ventasResponse as List).fold<double>(
          0, (sum, v) => sum + ((v['monto'] as num?)?.toDouble() ?? 0));

      // Gastos en rango
      final gastosResponse = await _supabase
          .from('expenses')
          .select('monto')
          .eq('company_id', companyId)
          .filter('fecha', 'gte', desdeStr)
          .filter('fecha', 'lte', hastaStr);

      final gastosTotales = (gastosResponse as List).fold<double>(
          0, (sum, g) => sum + ((g['monto'] as num?)?.toDouble() ?? 0));

      return ventasTotales - gastosTotales;
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener ganancias: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }
}
