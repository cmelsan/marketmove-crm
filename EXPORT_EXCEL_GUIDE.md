# Funcionalidad de Exportación a Excel

## 📋 Descripción
Se ha añadido la funcionalidad completa para exportar datos a archivos Excel desde la aplicación CRM. Esta función permite descargar datos de:
- **Ventas** - todas las transacciones
- **Gastos** - registro de gastos
- **Clientes** - listado de clientes
- **Productos** - inventario de productos

## 🚀 Archivos Creados/Modificados

### 1. **ExcelExportService** 
📄 `lib/src/shared/services/excel_export_service.dart`
- Servicio principal con métodos para exportar cada tipo de dato
- Métodos disponibles:
  - `exportVentasToExcel()` - Exporta todas las ventas
  - `exportGastosToExcel()` - Exporta todos los gastos
  - `exportClientesToExcel()` - Exporta listado de clientes
  - `exportProductsToExcel()` - Exporta catálogo de productos
  - `exportResumenToExcel()` - Exporta reporte resumido con análisis

### 2. **ExportButton Widget**
📄 `lib/src/shared/widgets/export_button.dart`
- Widget reutilizable para botones de exportación
- Características:
  - Indicador de carga durante la exportación
  - Notificaciones de éxito/error
  - Callbacks personalizables
  - Diseño responsive

### 3. **VentasListPage (Modificado)**
📄 `lib/src/features/ventas/pages/ventas_list_page.dart`
- Integración del botón de exportación
- Botón visible en la barra de filtros
- Exporta datos filtrados según el estado seleccionado

## 🔧 Cómo Usar

### En la Página de Ventas
```dart
ExportButton(
  label: 'Exportar',
  icon: Icons.download,
  data: _ventas,
  tipoExportacion: 'ventas',
  nombreArchivo: 'Ventas_${DateTime.now().toIso8601String().split('T')[0]}',
  onSuccess: () {
    // Acción al exportar exitosamente
  },
  onError: (error) {
    // Manejo de errores
  },
)
```

### Parámetros del ExportButton
| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|----------|-------------|
| `data` | `List<Map<String,dynamic>>` | ✅ | Datos a exportar |
| `tipoExportacion` | `String` | ✅ | 'ventas', 'gastos', 'clientes', 'productos' |
| `nombreArchivo` | `String` | ✅ | Nombre del archivo sin extensión |
| `label` | `String` | ❌ | Texto del botón (default: 'Exportar a Excel') |
| `icon` | `IconData` | ❌ | Icono del botón (default: Icons.download) |
| `onSuccess` | `VoidCallback` | ❌ | Callback al exportar correctamente |
| `onError` | `Function(String)` | ❌ | Callback en caso de error |

## 📊 Formato de Salida

### Excel para Ventas
```
| ID | Empresa | Vendedor | Producto | Cliente | Cantidad | Precio | Monto | Pago | Estado | Fecha |
```

### Excel para Gastos
```
| ID | Empresa | Usuario | Descripción | Monto | Categoría | Pago | Estado | Fecha | Notas |
```

### Excel para Clientes
```
| ID | Nombre | Email | Teléfono | Dirección | Ciudad | Es Frecuente | Fecha Creación |
```

### Excel para Productos
```
| ID | Nombre | Descripción | SKU | Precio | Stock | Categoría | Fecha Creación |
```

## 🔐 Dependencias
La funcionalidad utiliza la librería `excel: ^2.0.0` ya incluida en `pubspec.yaml`

## 💻 Compatibilidad
- ✅ **Web** - Descarga automática en navegador
- ✅ **Mobile (Android/iOS)** - Guarda en carpeta de descargas
- ✅ **Desktop** - Descarga en carpeta de descargas del sistema

## 📥 Próximos Pasos

Puedes integrar el botón en otras páginas de la misma manera:

### Para Gastos
```dart
ExportButton(
  data: _gastos,
  tipoExportacion: 'gastos',
  nombreArchivo: 'Gastos_${DateTime.now().toIso8601String().split('T')[0]}',
)
```

### Para Clientes
```dart
ExportButton(
  data: _clientes,
  tipoExportacion: 'clientes',
  nombreArchivo: 'Clientes_${DateTime.now().toIso8601String().split('T')[0]}',
)
```

### Para Productos
```dart
ExportButton(
  data: _productos,
  tipoExportacion: 'productos',
  nombreArchivo: 'Productos_${DateTime.now().toIso8601String().split('T')[0]}',
)
```

## 🎨 Personalización

Puedes personalizar el estilo del botón modificando `export_button.dart`:

```dart
// Cambiar color
backgroundColor: Colors.green.shade600,

// Cambiar tamaño
padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),

// Cambiar texto de carga
label: Text(_isLoading ? 'Descargando...' : widget.label),
```

## ⚠️ Notas Importantes
- Los archivos se generan con timestamp automático para evitar duplicados
- Los datos se exportan tal como están en la base de datos
- Se respetan los filtros aplicados en la UI
- La exportación es asincrónica y muestra indicador de progreso

## 🐛 Solución de Problemas

### Error: "Archivo no se descarga"
- Verifica que estés en la plataforma web (Chrome, Edge, Firefox)
- Revisa que haya datos disponibles para exportar

### Error: "Tipo de exportación no válido"
- Asegúrate que `tipoExportacion` sea uno de: 'ventas', 'gastos', 'clientes', 'productos'

### Campos vacíos en Excel
- Revisa que los datos vengan correctamente de la BD
- Verifica los nombres de las columnas en el servicio

