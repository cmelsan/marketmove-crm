/// Servicio de Gastos

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

abstract class IGastosService {
  Future<List<Gasto>> obtenerGastos();
  Future<Gasto?> obtenerGastoPorId(String id);
  Future<Gasto> crearGasto(Gasto gasto);
  Future<Gasto> actualizarGasto(Gasto gasto);
  Future<void> eliminarGasto(String id);
  Future<double> obtenerTotalGastos();
}

class GastosService implements IGastosService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String tableName = 'expenses';

  @override
  Future<List<Gasto>> obtenerGastos() async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .order('fecha', ascending: false);
      
      return (response as List)
          .map((json) => Gasto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener gastos: ${e.message}');
    }
  }

  @override
  Future<Gasto?> obtenerGastoPorId(String id) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('id', id)
          .maybeSingle();
      
      return response != null ? Gasto.fromJson(response as Map<String, dynamic>) : null;
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener gasto: ${e.message}');
    }
  }

  @override
  Future<Gasto> crearGasto(Gasto gasto) async {
    try {
      final response = await _supabase
          .from(tableName)
          .insert(gasto.toJson())
          .select()
          .single();
      
      return Gasto.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al crear gasto: ${e.message}');
    }
  }

  @override
  Future<Gasto> actualizarGasto(Gasto gasto) async {
    try {
      final response = await _supabase
          .from(tableName)
          .update(gasto.toJson())
          .eq('id', gasto.id)
          .select()
          .single();
      
      return Gasto.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al actualizar gasto: ${e.message}');
    }
  }

  @override
  Future<void> eliminarGasto(String id) async {
    try {
      await _supabase
          .from(tableName)
          .delete()
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Error al eliminar gasto: ${e.message}');
    }
  }

  @override
  Future<double> obtenerTotalGastos() async {
    try {
      final response = await _supabase
          .from(tableName)
          .select('monto');

      double total = 0;
      for (var item in response) {
        total += (item['monto'] as num?)?.toDouble() ?? 0;
      }
      return total;
    } on PostgrestException catch (e) {
      throw Exception('Error al calcular total: ${e.message}');
    }
  }
}
