/// Modelo base para usuarios
class User {
  final String id;
  final String nombre;
  final String email;
  final String? fotoPerfil;
  final DateTime fechaCreacion;

  User({
    required this.id,
    required this.nombre,
    required this.email,
    this.fotoPerfil,
    required this.fechaCreacion,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      email: json['email'] as String,
      fotoPerfil: json['fotoPerfil'] as String?,
      fechaCreacion: DateTime.parse(json['fechaCreacion'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'fotoPerfil': fotoPerfil,
      'fechaCreacion': fechaCreacion.toIso8601String(),
    };
  }
}
