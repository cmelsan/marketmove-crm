/// Repositorio de Gastos

import '../services/services.dart';
import '../models/models.dart';

abstract class IGastosRepository {
  Future<List<Gasto>> obtenerGastos();
  Future<Gasto?> obtenerGastoPorId(String id);
  Future<Gasto> crearGasto(Gasto gasto);
  Future<Gasto> actualizarGasto(Gasto gasto);
  Future<void> eliminarGasto(String id);
}

class GastosRepository implements IGastosRepository {
  final IGastosService _service;

  GastosRepository({required IGastosService service}) : _service = service;

  @override
  Future<List<Gasto>> obtenerGastos() => _service.obtenerGastos();

  @override
  Future<Gasto?> obtenerGastoPorId(String id) => _service.obtenerGastoPorId(id);

  @override
  Future<Gasto> crearGasto(Gasto gasto) => _service.crearGasto(gasto);

  @override
  Future<Gasto> actualizarGasto(Gasto gasto) => _service.actualizarGasto(gasto);

  @override
  Future<void> eliminarGasto(String id) => _service.eliminarGasto(id);
}
