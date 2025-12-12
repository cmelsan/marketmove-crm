// EJEMPLOS DE INTEGRACIÓN DE EXPORT BUTTON EN OTRAS PÁGINAS
// Nota: Este archivo es SOLO para referencia. No es código compilable.

/* ============================================================
   1. PÁGINA DE GASTOS - gastos_list_page.dart
   ============================================================ */

// Agregar el import al inicio del archivo:
// import '../../../shared/widgets/export_button.dart';

// En el método build(), dentro de la barra de herramientas (después del filtro de estado):
/*
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text('Estado:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              ...['Todos', 'pendiente', 'aprobado', 'rechazado'].map((estado) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(estado),
                    selected: _filterEstado == estado,
                    onSelected: (selected) => setState(() => _filterEstado = estado),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
      const SizedBox(width: 16),
      ExportButton(
        label: 'Exportar',
        icon: Icons.download,
        data: _gastos,
        tipoExportacion: 'gastos',
        nombreArchivo: 'Gastos_${DateTime.now().toIso8601String().split('T')[0]}',
        onSuccess: () {
          // Mostrar notificación personalizada si lo deseas
        },
      ),
    ],
  ),
),
*/

/* ============================================================
   2. PÁGINA DE CLIENTES - customers_list_page.dart
   ============================================================ */

// import '../../../shared/widgets/export_button.dart';

// En el método build():
/*
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Buscar cliente...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (value) => setState(() {}),
        ),
      ),
      const SizedBox(width: 12),
      ExportButton(
        label: 'Exportar',
        data: _clientes,
        tipoExportacion: 'clientes',
        nombreArchivo: 'Clientes_${DateTime.now().toIso8601String().split('T')[0]}',
      ),
    ],
  ),
),
*/

/* ============================================================
   3. PÁGINA DE PRODUCTOS - products_list_page.dart
   ============================================================ */

// import '../../../shared/widgets/export_button.dart';

// En AppBar actions:
/*
AppBar(
  title: const Text('Productos'),
  actions: [
    // Botón de exportación en la AppBar
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ExportButton(
        label: 'Exportar',
        icon: Icons.download,
        data: _productos,
        tipoExportacion: 'productos',
        nombreArchivo: 'Productos_${DateTime.now().toIso8601String().split('T')[0]}',
      ),
    ),
    IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarDatos),
    IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/dashboard')),
  ],
),
*/

/* ============================================================
   4. PÁGINA DE RESUMEN/DASHBOARD - resumen_page.dart
   ============================================================ */

// import '../../../shared/widgets/export_button.dart';

// Para exportar un reporte resumido con estadísticas:
/*
ElevatedButton.icon(
  icon: const Icon(Icons.download),
  label: const Text('Exportar Reporte'),
  onPressed: () async {
    // Preparar datos del resumen
    final resumenData = {
      'totalVentas': _totalVentas,
      'numeroVentas': _numeroVentas,
      'promedioVenta': _totalVentas / (_numeroVentas > 0 ? _numeroVentas : 1),
      'totalGastos': _totalGastos,
      'numeroGastos': _numeroGastos,
      'promedioGasto': _totalGastos / (_numeroGastos > 0 ? _numeroGastos : 1),
    };

    try {
      await ExcelExportService.exportResumenToExcel(
        resumenData: resumenData,
        nombreArchivo: 'Reporte_${DateTime.now().toIso8601String().split('T')[0]}',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Reporte exportado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
),
*/

/* ============================================================
   5. EXPORTAR CON DATOS FILTRADOS (VENTAS AVANZADO)
   ============================================================ */

// Si deseas exportar solo las ventas que cumplen los filtros activos:

/*
List<Map<String, dynamic>> _obtenerVentasFiltradas() {
  return _ventas.where((venta) {
    final coincideEstado = _filterEstado == 'Todos' || 
        (venta['estado'] ?? '').toString().toLowerCase() == _filterEstado.toLowerCase();
    final coincideBusqueda = _searchController.text.isEmpty ||
        _obtenerNombreCliente(venta['cliente_id']).toLowerCase()
            .contains(_searchController.text.toLowerCase());
    
    return coincideEstado && coincideBusqueda;
  }).toList();
}

// Luego en el widget ExportButton:
ExportButton(
  data: _obtenerVentasFiltradas(), // Usar datos filtrados
  tipoExportacion: 'ventas',
  nombreArchivo: 'Ventas_Filtradas_${DateTime.now().toIso8601String().split('T')[0]}',
),
*/

/* ============================================================
   6. EXPORTACIÓN PERSONALIZADA (PERSONALIZACIÓN AVANZADA)
   ============================================================ */

// Si necesitas exportar con columnas personalizadas, puedes crear
// un nuevo método en ExcelExportService:

/*
static Future<void> exportVentasPersonalizadas(
  List<Map<String, dynamic>> ventas, {
  required String nombreArchivo,
  required List<String> columnas, // ['nombre_cliente', 'monto', 'fecha']
}) async {
  final excel = Excel.createExcel();
  final sheet = excel['Ventas Personalizadas'];

  // Usar los encabezados especificados
  sheet.appendRow(columnas);

  // Datos según columnas solicitadas
  for (var venta in ventas) {
    final fila = columnas.map((col) => venta[col] ?? '').toList();
    sheet.appendRow(fila);
  }

  await _saveExcel(excel, nombreArchivo);
}

// Uso:
ExportButton(
  data: _ventas,
  tipoExportacion: 'ventas_custom', // Personalizado
  nombreArchivo: 'Ventas_Resumidas',
  onSuccess: () => _mostrarNotificacion('Descarga completada'),
),
*/

