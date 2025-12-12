/// Repositorio de Ventas
/// 
/// Capa de acceso a datos para ventas
/// Abstrae la lógica de acceso a base de datos (Firestore, API, etc.)

import '../services/services.dart';
import '../models/models.dart';

abstract class IVentasRepository {
  /// Obtener todas las ventas
  Future<List<Venta>> obtenerVentas();

  /// Obtener venta por ID
  Future<Venta?> obtenerVentaPorId(String id);

  /// Crear nueva venta
  Future<Venta> crearVenta(Venta venta);

  /// Actualizar venta
  Future<Venta> actualizarVenta(Venta venta);

  /// Eliminar venta
  Future<void> eliminarVenta(String id);
}

class VentasRepository implements IVentasRepository {
  final IVentasService _service;

  VentasRepository({required IVentasService service}) : _service = service;

  @override
  Future<List<Venta>> obtenerVentas() {
    return _service.obtenerVentas();
  }

  @override
  Future<Venta?> obtenerVentaPorId(String id) {
    return _service.obtenerVentaPorId(id);
  }

  @override
  Future<Venta> crearVenta(Venta venta) {
    return _service.crearVenta(venta);
  }

  @override
  Future<Venta> actualizarVenta(Venta venta) {
    return _service.actualizarVenta(venta);
  }

  @override
  Future<void> eliminarVenta(String id) {
    return _service.eliminarVenta(id);
  }
}
