/// Modelo de Credenciales
/// 
/// Estructura para manejar credenciales de login
/// Incluye:
/// - email: Correo electrónico
/// - password: Contraseña

class Credentials {
  final String email;
  final String password;

  Credentials({
    required this.email,
    required this.password,
  });

  /// Validar que las credenciales sean válidas
  bool isValid() {
    return email.isNotEmpty && 
           email.contains('@') && 
           password.isNotEmpty && 
           password.length >= 6;
  }
}
