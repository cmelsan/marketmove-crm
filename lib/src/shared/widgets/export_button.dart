import 'package:flutter/material.dart';
import '../services/excel_export_service.dart';

class ExportButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final List<Map<String, dynamic>> data;
  final String tipoExportacion; // 'ventas', 'gastos', 'clientes', 'productos'
  final String nombreArchivo;
  final VoidCallback? onSuccess;
  final Function(String error)? onError;

  const ExportButton({
    Key? key,
    this.label = 'Exportar a Excel',
    this.icon = Icons.download,
    required this.data,
    required this.tipoExportacion,
    required this.nombreArchivo,
    this.onSuccess,
    this.onError,
  }) : super(key: key);

  @override
  State<ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<ExportButton> {
  bool _isLoading = false;

  void _exportar() async {
    setState(() => _isLoading = true);

    try {
      switch (widget.tipoExportacion) {
        case 'ventas':
          await ExcelExportService.exportVentasToExcel(
            widget.data,
            nombreArchivo: widget.nombreArchivo,
          );
          break;
        case 'gastos':
          await ExcelExportService.exportGastosToExcel(
            widget.data,
            nombreArchivo: widget.nombreArchivo,
          );
          break;
        case 'clientes':
          await ExcelExportService.exportClientesToExcel(
            widget.data,
            nombreArchivo: widget.nombreArchivo,
          );
          break;
        case 'productos':
          await ExcelExportService.exportProductsToExcel(
            widget.data,
            nombreArchivo: widget.nombreArchivo,
          );
          break;
        default:
          throw Exception('Tipo de exportación no válido');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Archivo exportado: ${widget.nombreArchivo}.xlsx'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        widget.onSuccess?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        widget.onError?.call(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _exportar,
      icon: _isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).primaryColor,
                ),
              ),
            )
          : Icon(widget.icon),
      label: Text(_isLoading ? 'Exportando...' : widget.label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.grey.shade300,
      ),
    );
  }
}
