import 'package:excel/excel.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:io' as io;

class ExcelExportService {
  /// Exporta ventas a un archivo Excel
  static Future<void> exportVentasToExcel(
    List<Map<String, dynamic>> ventas, {
    required String nombreArchivo,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Ventas'];

    // Encabezados
    sheet.appendRow([
      'ID',
      'Empresa',
      'Vendedor',
      'Producto',
      'Cliente',
      'Cantidad',
      'Precio Unitario',
      'Monto Total',
      'Método de Pago',
      'Estado',
      'Fecha'
    ]);

    // Datos
    for (var venta in ventas) {
      sheet.appendRow([
        venta['id'] ?? '',
        venta['empresa'] ?? '',
        venta['vendedor'] ?? '',
        venta['producto'] ?? '',
        venta['cliente'] ?? '',
        venta['cantidad'] ?? 0,
        venta['precio_unitario'] ?? 0.0,
        venta['monto'] ?? 0.0,
        venta['metodo_pago'] ?? '',
        venta['estado'] ?? '',
        venta['fecha'] ?? '',
      ]);
    }

    await _saveExcel(excel, nombreArchivo);
  }

  /// Exporta gastos a un archivo Excel
  static Future<void> exportGastosToExcel(
    List<Map<String, dynamic>> gastos, {
    required String nombreArchivo,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Gastos'];

    // Encabezados
    sheet.appendRow([
      'ID',
      'Empresa',
      'Usuario',
      'Descripción',
      'Monto',
      'Categoría',
      'Método de Pago',
      'Estado',
      'Fecha',
      'Notas'
    ]);

    // Datos
    for (var gasto in gastos) {
      sheet.appendRow([
        gasto['id'] ?? '',
        gasto['empresa'] ?? '',
        gasto['usuario'] ?? '',
        gasto['descripcion'] ?? '',
        gasto['monto'] ?? 0.0,
        gasto['categoria'] ?? '',
        gasto['metodo_pago'] ?? '',
        gasto['estado'] ?? '',
        gasto['fecha'] ?? '',
        gasto['notas'] ?? '',
      ]);
    }

    await _saveExcel(excel, nombreArchivo);
  }

  /// Exporta clientes a un archivo Excel
  static Future<void> exportClientesToExcel(
    List<Map<String, dynamic>> clientes, {
    required String nombreArchivo,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Clientes'];

    // Encabezados
    sheet.appendRow([
      'ID',
      'Nombre',
      'Email',
      'Teléfono',
      'Dirección',
      'Ciudad',
      'Es Frecuente',
      'Fecha Creación'
    ]);

    // Datos
    for (var cliente in clientes) {
      sheet.appendRow([
        cliente['id'] ?? '',
        cliente['nombre'] ?? '',
        cliente['email'] ?? '',
        cliente['telefono'] ?? '',
        cliente['direccion'] ?? '',
        cliente['ciudad'] ?? '',
        cliente['es_frecuente'] == true ? 'Sí' : 'No',
        cliente['created_at'] ?? '',
      ]);
    }

    await _saveExcel(excel, nombreArchivo);
  }

  /// Exporta productos a un archivo Excel
  static Future<void> exportProductsToExcel(
    List<Map<String, dynamic>> productos, {
    required String nombreArchivo,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Productos'];

    // Encabezados
    sheet.appendRow([
      'ID',
      'Nombre',
      'Descripción',
      'SKU',
      'Precio',
      'Stock',
      'Categoría',
      'Fecha Creación'
    ]);

    // Datos
    for (var producto in productos) {
      sheet.appendRow([
        producto['id'] ?? '',
        producto['nombre'] ?? '',
        producto['descripcion'] ?? '',
        producto['sku'] ?? '',
        producto['precio'] ?? 0.0,
        producto['stock'] ?? 0,
        producto['categoria'] ?? '',
        producto['created_at'] ?? '',
      ]);
    }

    await _saveExcel(excel, nombreArchivo);
  }

  /// Exporta reporte resumido (Resumen de Ventas, Gastos, etc)
  static Future<void> exportResumenToExcel({
    required Map<String, dynamic> resumenData,
    required String nombreArchivo,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Resumen'];

    // Título
    sheet.appendRow(['REPORTE RESUMIDO']);
    sheet.appendRow([]);

    // Sección de Ventas
    sheet.appendRow(['VENTAS', '']);
    sheet.appendRow(['Total Ventas', resumenData['totalVentas'] ?? 0.0]);
    sheet.appendRow(['Número de Transacciones', resumenData['numeroVentas'] ?? 0]);
    sheet.appendRow(['Promedio por Venta', resumenData['promedioVenta'] ?? 0.0]);
    sheet.appendRow([]);

    // Sección de Gastos
    sheet.appendRow(['GASTOS', '']);
    sheet.appendRow(['Total Gastos', resumenData['totalGastos'] ?? 0.0]);
    sheet.appendRow(['Número de Gastos', resumenData['numeroGastos'] ?? 0]);
    sheet.appendRow(['Promedio por Gasto', resumenData['promedioGasto'] ?? 0.0]);
    sheet.appendRow([]);

    // Sección de Utilidad
    sheet.appendRow(['UTILIDAD', '']);
    final totalVentas = resumenData['totalVentas'] ?? 0.0;
    final totalGastos = resumenData['totalGastos'] ?? 0.0;
    sheet.appendRow(['Utilidad Neta', totalVentas - totalGastos]);
    sheet.appendRow(['Margen (%)', totalVentas > 0 ? ((totalVentas - totalGastos) / totalVentas * 100).toStringAsFixed(2) : '0.00']);

    await _saveExcel(excel, nombreArchivo);
  }

  /// Guarda el archivo Excel (funciona en Web y Mobile)
  static Future<void> _saveExcel(Excel excel, String nombreArchivo) async {
    final bytes = excel.save();
    
    if (bytes != null) {
      // Detectar plataforma
      try {
        // Intenta para Web
        final blob = html.Blob([Uint8List.fromList(bytes)]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement()
          ..href = url
          ..download = '${nombreArchivo}.xlsx';
        anchor.click();
        html.Url.revokeObjectUrl(url);
      } catch (e) {
        // Fallback para Mobile
        try {
          final file = io.File(
            '/storage/emulated/0/Download/${nombreArchivo}.xlsx',
          );
          await file.writeAsBytes(bytes);
        } catch (mobileError) {
          throw Exception('Error al guardar archivo: $e, $mobileError');
        }
      }
    }
  }
}
