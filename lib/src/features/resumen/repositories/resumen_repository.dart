/// Repositorio de Resumen

import '../services/services.dart';
import '../models/models.dart';

abstract class IResumenRepository {
  Future<DashboardStats> obtenerEstadisticas();
  Future<List<Map<String, dynamic>>> obtenerDatosGrafico(String tipo);
}

class ResumenRepository implements IResumenRepository {
  final IResumenService _service;

  ResumenRepository({required IResumenService service}) : _service = service;

  @override
  Future<DashboardStats> obtenerEstadisticas() => _service.obtenerEstadisticas();

  @override
  Future<List<Map<String, dynamic>>> obtenerDatosGrafico(String tipo) => _service.obtenerDatosGrafico(tipo);
}
