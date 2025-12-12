/// Sistema de Logging para la aplicación

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class AppLogger {
  static const String _prefix = '[MarketMove]';

  /// Log de debug
  static void debug(String message, {String tag = 'DEBUG'}) {
    _log(LogLevel.debug, message, tag);
  }

  /// Log de información
  static void info(String message, {String tag = 'INFO'}) {
    _log(LogLevel.info, message, tag);
  }

  /// Log de advertencia
  static void warning(String message, {String tag = 'WARNING'}) {
    _log(LogLevel.warning, message, tag);
  }

  /// Log de error
  static void error(String message, {String tag = 'ERROR', StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag);
    if (stackTrace != null) {
      print('$_prefix StackTrace: $stackTrace');
    }
  }

  static void _log(LogLevel level, String message, String tag) {
    final timestamp = DateTime.now().toIso8601String();
    print('$_prefix [$timestamp] [$tag] $message');
  }
}
