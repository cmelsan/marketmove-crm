/// Extensiones de utilidad para Números

extension NumExtensions on num {
  /// Formatear como moneda
  String formatAsCurrency({String symbol = '\$'}) {
    return '$symbol${toStringAsFixed(2)}';
  }

  /// Formatear como porcentaje
  String formatAsPercentage() {
    return '${toStringAsFixed(2)}%';
  }
}
