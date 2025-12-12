/// Extensiones de utilidad para Strings

extension StringExtensions on String {
  /// Validar email
  bool isValidEmail() {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(this);
  }

  /// Validar contraseña (mínimo 6 caracteres)
  bool isValidPassword() => length >= 6;

  /// Capitalizar primera letra
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Convertir a camelCase
  String toCamelCase() {
    List<String> words = split(' ');
    return words.asMap().entries.map((entry) {
      return entry.key == 0 ? entry.value.toLowerCase() : entry.value.capitalize();
    }).join();
  }
}
