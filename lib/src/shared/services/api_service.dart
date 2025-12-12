/// Servicio base para conectarse con APIs
abstract class BaseService {
  Future<T> get<T>(String endpoint);
  Future<T> post<T>(String endpoint, {required Map<String, dynamic> body});
  Future<T> put<T>(String endpoint, {required Map<String, dynamic> body});
  Future<void> delete(String endpoint);
}

/// Implementación básica del servicio
class ApiService extends BaseService {
  final String baseUrl;

  ApiService({required this.baseUrl});

  @override
  Future<T> get<T>(String endpoint) async {
    // TODO: Implementar lógica GET
    throw UnimplementedError();
  }

  @override
  Future<T> post<T>(String endpoint, {required Map<String, dynamic> body}) async {
    // TODO: Implementar lógica POST
    throw UnimplementedError();
  }

  @override
  Future<T> put<T>(String endpoint, {required Map<String, dynamic> body}) async {
    // TODO: Implementar lógica PUT
    throw UnimplementedError();
  }

  @override
  Future<void> delete(String endpoint) async {
    // TODO: Implementar lógica DELETE
    throw UnimplementedError();
  }
}
