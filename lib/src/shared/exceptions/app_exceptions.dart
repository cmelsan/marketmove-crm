/// Clase para manejar excepciones personalizadas

class AppException implements Exception {
  final String mensaje;
  final String? codigo;
  final dynamic stackTrace;

  AppException({
    required this.mensaje,
    this.codigo,
    this.stackTrace,
  });

  @override
  String toString() => mensaje;
}

class NetworkException extends AppException {
  NetworkException({String? mensaje, String? codigo})
      : super(
          mensaje: mensaje ?? 'Error de conexión',
          codigo: codigo ?? 'network_error',
        );
}

class FirebaseException extends AppException {
  FirebaseException({required String mensaje, String? codigo})
      : super(
          mensaje: mensaje,
          codigo: codigo ?? 'firebase_error',
        );
}

class ValidationException extends AppException {
  ValidationException({required String mensaje})
      : super(
          mensaje: mensaje,
          codigo: 'validation_error',
        );
}
