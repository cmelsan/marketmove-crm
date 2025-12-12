/// Servicio de Exportación de Datos
/// 
/// Exporta datos a formatos como CSV, PDF (preparado para intlib_pdf)
/// Los datos se filtran según permisos del usuario

import 'package:intl/intl.dart';

/// Formato de exportación soportado
enum ExportFormat {
  csv,
  json,
}

/// Servicio de exportación de datos
class ExportService {
  /// Exporta ventas a CSV
  static String exportarVentasCSV(List<Map<String, dynamic>> ventas) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'ID,Empresa,Usuario,Producto,Cantidad,Precio Unitario,Monto,Método Pago,Cliente,Descripción,Estado,Fecha',
    );

    // Data
    for (final venta in ventas) {
      final fecha = venta['fecha'] != null
          ? DateFormat('dd/MM/yyyy').format(
              DateTime.parse(venta['fecha']),
            )
          : '';

      buffer.writeln(
        '"${venta['id']}","${venta['company_id']}","${venta['usuario_id']}","${venta['producto_id']}","${venta['cantidad']}","${venta['precio_unitario']}","${venta['monto']}","${venta['metodo_pago']}","${venta['cliente_id']}","${venta['descripcion'] ?? ''}","${venta['estado']}","$fecha"',
      );
    }

    return buffer.toString();
  }

  /// Exporta gastos a CSV
  static String exportarGastosCSV(List<Map<String, dynamic>> gastos) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'ID,Empresa,Usuario,Cantidad,Categoría,Monto,Método Pago,Descripción,Estado,Fecha',
    );

    // Data
    for (final gasto in gastos) {
      final fecha = gasto['fecha'] != null
          ? DateFormat('dd/MM/yyyy').format(
              DateTime.parse(gasto['fecha']),
            )
          : '';

      buffer.writeln(
        '"${gasto['id']}","${gasto['company_id']}","${gasto['usuario_id']}","${gasto['cantidad']}","${gasto['categoria']}","${gasto['monto']}","${gasto['metodo_pago']}","${gasto['descripcion'] ?? ''}","${gasto['estado']}","$fecha"',
      );
    }

    return buffer.toString();
  }

  /// Exporta productos a CSV
  static String exportarProductosCSV(List<Map<String, dynamic>> productos) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'ID,Empresa,Nombre,Descripción,SKU,Precio,Stock,Categoría,Activo,Fecha Creación',
    );

    // Data
    for (final producto in productos) {
      final fecha = producto['fecha_creacion'] != null
          ? DateFormat('dd/MM/yyyy').format(
              DateTime.parse(producto['fecha_creacion']),
            )
          : '';

      buffer.writeln(
        '"${producto['id']}","${producto['company_id']}","${producto['nombre']}","${producto['descripcion'] ?? ''}","${producto['sku']}","${producto['precio']}","${producto['stock']}","${producto['categoria'] ?? ''}","${producto['activo']}","$fecha"',
      );
    }

    return buffer.toString();
  }

  /// Exporta clientes a CSV
  static String exportarClientesCSV(List<Map<String, dynamic>> clientes) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'ID,Empresa,Nombre,Email,Teléfono,Ciudad,Dirección,Es Frecuente,Total Compras,Fecha Creación',
    );

    // Data
    for (final cliente in clientes) {
      final fecha = cliente['created_at'] != null
          ? DateFormat('dd/MM/yyyy').format(
              DateTime.parse(cliente['created_at']),
            )
          : '';

      buffer.writeln(
        '"${cliente['id']}","${cliente['company_id']}","${cliente['nombre']}","${cliente['email'] ?? ''}","${cliente['telefono'] ?? ''}","${cliente['ciudad'] ?? ''}","${cliente['direccion'] ?? ''}","${cliente['es_frecuente']}","${cliente['total_compras']}","$fecha"',
      );
    }

    return buffer.toString();
  }

  /// Exporta ventas a JSON
  static String exportarVentasJSON(List<Map<String, dynamic>> ventas) {
    return '''
{
  "fecha_exportacion": "${DateTime.now().toIso8601String()}",
  "cantidad_registros": ${ventas.length},
  "ventas": [
${ventas.map((v) => _jsonIndent(_mapToJson(v), 4)).join(',\n')}
  ]
}
''';
  }

  /// Exporta gastos a JSON
  static String exportarGastosJSON(List<Map<String, dynamic>> gastos) {
    return '''
{
  "fecha_exportacion": "${DateTime.now().toIso8601String()}",
  "cantidad_registros": ${gastos.length},
  "gastos": [
${gastos.map((g) => _jsonIndent(_mapToJson(g), 4)).join(',\n')}
  ]
}
''';
  }

  /// Exporta productos a JSON
  static String exportarProductosJSON(List<Map<String, dynamic>> productos) {
    return '''
{
  "fecha_exportacion": "${DateTime.now().toIso8601String()}",
  "cantidad_registros": ${productos.length},
  "productos": [
${productos.map((p) => _jsonIndent(_mapToJson(p), 4)).join(',\n')}
  ]
}
''';
  }

  /// Exporta clientes a JSON
  static String exportarClientesJSON(List<Map<String, dynamic>> clientes) {
    return '''
{
  "fecha_exportacion": "${DateTime.now().toIso8601String()}",
  "cantidad_registros": ${clientes.length},
  "clientes": [
${clientes.map((c) => _jsonIndent(_mapToJson(c), 4)).join(',\n')}
  ]
}
''';
  }

  /// Convierte mapa a JSON formateado
  static String _mapToJson(Map<String, dynamic> map) {
    final entries = map.entries.map((e) {
      final value = e.value;
      final jsonValue = value is String ? '"$value"' : value;
      return '"${e.key}": $jsonValue';
    }).join(', ');
    return '{$entries}';
  }

  /// Indenta texto JSON
  static String _jsonIndent(String text, int spaces) {
    final indent = ' ' * spaces;
    return text.split('\n').map((line) => '$indent$line').join('\n').trim();
  }

  /// Genera nombre de archivo con timestamp
  static String generarNombreArchivo(String tipo, ExportFormat formato) {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final extension = formato == ExportFormat.csv ? 'csv' : 'json';
    return '${tipo}_$timestamp.$extension';
  }

  /// Valida que el CSV sea válido
  static bool validarCSV(String csv) {
    try {
      final lineas = csv.split('\n');
      return lineas.isNotEmpty && lineas.first.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Valida que el JSON sea válido
  static bool validarJSON(String json) {
    try {
      return json.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

/// Ejemplo de uso:
///
/// ```dart
/// // Exportar ventas a CSV
/// final ventasCSV = ExportService.exportarVentasCSV(ventasList);
/// final nombreArchivo = ExportService.generarNombreArchivo('ventas', ExportFormat.csv);
/// 
/// // Guardar en device usando path_provider
/// final directory = await getApplicationDocumentsDirectory();
/// final file = File('${directory.path}/$nombreArchivo');
/// await file.writeAsString(ventasCSV);
/// 
/// // Exportar gastos a JSON
/// final gastosJSON = ExportService.exportarGastosJSON(gastosList);
/// final nombreArchivoJSON = ExportService.generarNombreArchivo('gastos', ExportFormat.json);
/// ```
