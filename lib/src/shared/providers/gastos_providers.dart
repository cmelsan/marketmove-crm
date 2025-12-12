/// Providers de Gastos con Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/gastos/services/services.dart';
import '../../features/gastos/repositories/repositories.dart';
import '../../features/gastos/models/models.dart';

// Proveedor del servicio de gastos
final gastosServiceProvider = Provider<IGastosService>((ref) {
  return GastosService();
});

// Proveedor del repositorio de gastos
final gastosRepositoryProvider = Provider<IGastosRepository>((ref) {
  final service = ref.watch(gastosServiceProvider);
  return GastosRepository(service: service);
});

// Proveedor para obtener lista de gastos
final gastosListProvider = FutureProvider<List<Gasto>>((ref) async {
  final repository = ref.watch(gastosRepositoryProvider);
  return repository.obtenerGastos();
});

// Proveedor para obtener gasto por ID
final gastoPorIdProvider = FutureProvider.autoDispose.family<Gasto?, String>((ref, id) async {
  final repository = ref.watch(gastosRepositoryProvider);
  return repository.obtenerGastoPorId(id);
});

// Proveedor para crear gasto
final crearGastoProvider = FutureProvider.autoDispose.family<Gasto, Gasto>((ref, gasto) async {
  final repository = ref.watch(gastosRepositoryProvider);
  final nuevoGasto = await repository.crearGasto(gasto);
  // Invalidar el provider de lista para refrescar
  ref.invalidate(gastosListProvider);
  return nuevoGasto;
});
