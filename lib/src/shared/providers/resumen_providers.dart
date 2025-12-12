/// Providers de Resumen/Dashboard con Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/resumen/services/services.dart';
import '../../features/resumen/repositories/repositories.dart';
import '../../features/resumen/models/models.dart';

// Proveedor del servicio de resumen
final resumenServiceProvider = Provider<IResumenService>((ref) {
  return ResumenService();
});

// Proveedor del repositorio de resumen
final resumenRepositoryProvider = Provider<IResumenRepository>((ref) {
  final service = ref.watch(resumenServiceProvider);
  return ResumenRepository(service: service);
});

// Proveedor para obtener estadísticas del dashboard
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final repository = ref.watch(resumenRepositoryProvider);
  return repository.obtenerEstadisticas();
});

// Proveedor para obtener datos de gráficos
final graficosDataProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, tipo) async {
  final repository = ref.watch(resumenRepositoryProvider);
  return repository.obtenerDatosGrafico(tipo);
});
