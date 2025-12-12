/// Servicio de Productos

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

abstract class IProductosService {
  Future<List<Producto>> obtenerProductos();
  Future<Producto?> obtenerProductoPorId(String id);
  Future<Producto> crearProducto(Producto producto);
  Future<Producto> actualizarProducto(Producto producto);
  Future<void> eliminarProducto(String id);
  Future<List<Producto>> obtenerProductosPorCategoria(String categoria);
}

class ProductosService implements IProductosService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String tableName = 'products';

  @override
  Future<List<Producto>> obtenerProductos() async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('activo', true)
          .order('nombre', ascending: true);
      
      return (response as List)
          .map((json) => Producto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener productos: ${e.message}');
    }
  }

  @override
  Future<Producto?> obtenerProductoPorId(String id) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('id', id)
          .maybeSingle();
      
      return response != null ? Producto.fromJson(response as Map<String, dynamic>) : null;
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener producto: ${e.message}');
    }
  }

  @override
  Future<Producto> crearProducto(Producto producto) async {
    try {
      final response = await _supabase
          .from(tableName)
          .insert(producto.toJson())
          .select()
          .single();
      
      return Producto.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al crear producto: ${e.message}');
    }
  }

  @override
  Future<Producto> actualizarProducto(Producto producto) async {
    try {
      final response = await _supabase
          .from(tableName)
          .update(producto.toJson())
          .eq('id', producto.id)
          .select()
          .single();
      
      return Producto.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw Exception('Error al actualizar producto: ${e.message}');
    }
  }

  @override
  Future<void> eliminarProducto(String id) async {
    try {
      await _supabase
          .from(tableName)
          .delete()
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Error al eliminar producto: ${e.message}');
    }
  }

  @override
  Future<List<Producto>> obtenerProductosPorCategoria(String categoria) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('categoria', categoria)
          .eq('activo', true)
          .order('nombre', ascending: true);
      
      return (response as List)
          .map((json) => Producto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Error al obtener productos por categoría: ${e.message}');
    }
  }
}
