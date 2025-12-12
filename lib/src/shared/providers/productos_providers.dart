/// Providers de Productos con Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/productos/services/services.dart';
import '../../features/productos/repositories/repositories.dart';
import '../../features/productos/models/models.dart';

// Proveedor del servicio de productos
final productosServiceProvider = Provider<IProductosService>((ref) {
  return ProductosService();
});

// Proveedor del repositorio de productos
final productosRepositoryProvider = Provider<IProductosRepository>((ref) {
  final service = ref.watch(productosServiceProvider);
  return ProductosRepository(service: service);
});

// Proveedor para obtener lista de productos
final productosListProvider = FutureProvider<List<Producto>>((ref) async {
  final repository = ref.watch(productosRepositoryProvider);
  return repository.obtenerProductos();
});

// Proveedor para obtener producto por ID
final productoPorIdProvider = FutureProvider.autoDispose.family<Producto?, String>((ref, id) async {
  final repository = ref.watch(productosRepositoryProvider);
  return repository.obtenerProductoPorId(id);
});

// Proveedor para crear producto
final crearProductoProvider = FutureProvider.autoDispose.family<Producto, Producto>((ref, producto) async {
  final repository = ref.watch(productosRepositoryProvider);
  final nuevoProducto = await repository.crearProducto(producto);
  // Invalidar el provider de lista para refrescar
  ref.invalidate(productosListProvider);
  return nuevoProducto;
});
