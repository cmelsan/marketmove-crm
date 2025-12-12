/// Providers de Ventas con Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/ventas/services/services.dart';
import '../../features/ventas/repositories/repositories.dart';
import '../../features/ventas/models/models.dart';

// Proveedor del servicio de ventas
final ventasServiceProvider = Provider<IVentasService>((ref) {
  return VentasService();
});

// Proveedor del repositorio de ventas
final ventasRepositoryProvider = Provider<IVentasRepository>((ref) {
  final service = ref.watch(ventasServiceProvider);
  return VentasRepository(service: service);
});

// Proveedor para obtener lista de ventas
final ventasListProvider = FutureProvider<List<Venta>>((ref) async {
  final repository = ref.watch(ventasRepositoryProvider);
  return repository.obtenerVentas();
});

// Proveedor para obtener venta por ID
final ventaPorIdProvider = FutureProvider.autoDispose.family<Venta?, String>((ref, id) async {
  final repository = ref.watch(ventasRepositoryProvider);
  return repository.obtenerVentaPorId(id);
});

// Proveedor para crear venta
final crearVentaProvider = FutureProvider.autoDispose.family<Venta, Venta>((ref, venta) async {
  final repository = ref.watch(ventasRepositoryProvider);
  final nuevaVenta = await repository.crearVenta(venta);
  // Invalidar el provider de lista para refrescar
  ref.invalidate(ventasListProvider);
  return nuevaVenta;
});
