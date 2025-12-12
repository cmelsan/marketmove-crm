/// Utilitarios generales para la aplicación

import 'package:intl/intl.dart';

class AppUtils {
  /// Formatear fecha a formato legible
  static String formatDate(DateTime date, {String format = 'dd/MM/yyyy'}) {
    return DateFormat(format).format(date);
  }

  /// Formatear fecha y hora
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  /// Obtener diferencia de días entre dos fechas
  static int daysDifference(DateTime from, DateTime to) {
    return to.difference(from).inDays;
  }

  /// Validar si es hoy
  static bool isToday(DateTime date) {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  /// Generar ID único
  static String generateUniqueId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Buscar coincidencias en lista
  static List<T> search<T>(
    List<T> items,
    String query,
    String Function(T) selector,
  ) {
    if (query.isEmpty) return items;
    return items
        .where((item) => selector(item).toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
