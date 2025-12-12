/// Constantes de la Aplicación

class AppConstants {
  // Validaciones
  static const int minPasswordLength = 6;
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 500;

  // Timeouts
  static const Duration networkTimeout = Duration(seconds: 30);
  static const Duration databaseTimeout = Duration(seconds: 15);

  // Valores por defecto
  static const String defaultCurrency = 'USD';
  static const String defaultLocale = 'es_ES';

  // Estados
  static const String statusPending = 'pending';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Categorías de gastos
  static const List<String> expenseCategories = [
    'Alimentación',
    'Transporte',
    'Servicios',
    'Utilidades',
    'Otros',
  ];

  // Mensajes comunes
  static const String msgSuccess = 'Operación exitosa';
  static const String msgError = 'Error en la operación';
  static const String msgNetworkError = 'Error de conexión';
  static const String msgValidationError = 'Datos inválidos';
}
