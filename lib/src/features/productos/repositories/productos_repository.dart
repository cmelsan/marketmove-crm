/// Repositorio de Productos

import '../services/services.dart';
import '../models/models.dart';

abstract class IProductosRepository {
  Future<List<Producto>> obtenerProductos();
  Future<Producto?> obtenerProductoPorId(String id);
  Future<Producto> crearProducto(Producto producto);
  Future<Producto> actualizarProducto(Producto producto);
  Future<void> eliminarProducto(String id);
}

class ProductosRepository implements IProductosRepository {
  final IProductosService _service;

  ProductosRepository({required IProductosService service}) : _service = service;

  @override
  Future<List<Producto>> obtenerProductos() => _service.obtenerProductos();

  @override
  Future<Producto?> obtenerProductoPorId(String id) => _service.obtenerProductoPorId(id);

  @override
  Future<Producto> crearProducto(Producto producto) => _service.crearProducto(producto);

  @override
  Future<Producto> actualizarProducto(Producto producto) => _service.actualizarProducto(producto);

  @override
  Future<void> eliminarProducto(String id) => _service.eliminarProducto(id);
}
