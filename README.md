# 🚀 MarketMove CRM - Aplicación de Gestión Empresarial

**Estado:** ✅ 97% Backend Completado | 🔄 UI en Desarrollo  
**Última Actualización:** 12 Diciembre 2025  
**Versión:** 1.0.0

Una aplicación Flutter profesional para gestión de ventas, gastos, productos y clientes con Supabase como backend.

## 🆕 Últimas Actualizaciones (12 Dic 2025)

**✨ Funcionalidad de Exportación a Excel**
- Añadido ExcelExportService con soporte para múltiples tipos de datos
- Widget ExportButton reutilizable en todas las páginas
- Integrado en: Ventas, Gastos, Productos y Dashboard
- Botón de "Reportes" en el header del dashboard para exportar resumen financiero
- Compatible con Web, Android e iOS
- Ver: [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md)

**Páginas Actualizadas:**
- `lib/src/features/ventas/pages/ventas_list_page.dart` - Exportar ventas
- `lib/src/features/gastos/pages/gastos_list_page.dart` - Exportar gastos
- `lib/src/features/productos/pages/productos_list_page.dart` - Exportar productos
- `lib/src/features/resumen/pages/dashboard_page.dart` - Exportar reporte

## ⚡ Estado Actual

| Módulo | Estado | Detalles |
|--------|--------|----------|
| Backend | ✅ 100% | 9 modelos, 10 servicios, 40+ métodos |
| Base de Datos | ✅ 100% | 10 tablas, 13 políticas RLS, 8+ triggers |
| Autenticación | ✅ 100% | Email, Google OAuth, roles y permisos |
| Exportación Excel | ✅ 100% | Ventas, Gastos, Productos, Reportes |
| Servicios Avanzados | ✅ 100% | RealTime, Export, Notificaciones, Sync Offline |
| Documentación | ✅ 100% | 8000+ líneas en 10 archivos esenciales |
| Compilación | ✅ 0 Errores | 0 warnings críticos |
| **UI/Dashboard** | 🔄 40% | En desarrollo con exportación integrada |
| **Testing** | 🔄 0% | Pendiente |

## 📁 Estructura del Proyecto

```
lib/src/
├── core/services/
│   ├── realtime_service.dart       ✅ Datos en vivo (Supabase Realtime)
│   ├── export_service.dart         ✅ Exportar CSV/JSON
│   ├── notificacion_service.dart   ✅ Sistema de alertas
│   ├── sync_service.dart           ✅ Sincronización offline
│   └── permission_service.dart     ✅ Control de acceso RBAC
├── features/
│   ├── auth/                       ✅ Autenticación + Roles
│   ├── ventas/                     ✅ Gestión de ventas
│   ├── gastos/                     ✅ Control de gastos
│   ├── productos/                  ✅ Inventario
│   └── resumen/                    ✅ Dashboard + Reportes
└── models/
    ├── company.dart                ✅ Multi-tenancy
    ├── role.dart                   ✅ 4 roles predefinidos
    └── permission.dart             ✅ 18 permisos
```

## 🚀 Inicio Rápido

### 1️⃣ Primeros 5 minutos
```bash
# 1. Lee este archivo (README.md)
# 2. Lee _COMIENZA_AQUI.md para configuración inicial
# 3. Ejecuta: flutter pub get
# 4. Flutter run
```

### 2️⃣ Documentación Esencial
| Archivo | Propósito | Tiempo |
|---------|-----------|--------|
| [_COMIENZA_AQUI.md](_COMIENZA_AQUI.md) | ⭐ Empieza aquí | 5 min |
| [QUICK_START.md](QUICK_START.md) | Snippets de código | 10 min |
| [SUPABASE_SETUP.md](SUPABASE_SETUP.md) | Configurar Supabase | 15 min |
| [SERVICIOS_AVANZADOS.md](SERVICIOS_AVANZADOS.md) | 4 servicios nuevos | 20 min |
| [ARQUITECTURA.md](ARQUITECTURA.md) | Clean Architecture | 15 min |
| [DESARROLLO.md](DESARROLLO.md) | Guía de desarrollo | 15 min |

### 3️⃣ Para Testing
```bash
# Ver datos de prueba
cat PRUEBAS_SQL_RAPIDAS.md

# Ejecutar schema
cat EJECUTAR_SCHEMA.md
```

## 📦 Stack Tecnológico

**Frontend:**
- Flutter 3.38.3
- Dart 3.10.1
- Riverpod 2.6.1 (State Management)
- GoRouter 13.2.5 (Navegación)
- fl_chart (Gráficos)

**Backend:**
- Supabase (PostgreSQL + Auth)
- Row Level Security (RLS)
- Triggers automáticos
- Audit logging

**Arquitectura:**
- Clean Architecture (8 capas)
- Repository Pattern
- Service-based
- Multi-tenancy (company_id)

## 🎯 Servicios Implementados (Listos para Usar)

### 1. ExcelExportService ✨ NUEVO
```dart
// Exportar a Excel desde cualquier página
ExportButton(
  label: 'Exportar',
  data: _ventas,
  tipoExportacion: 'ventas',
  nombreArchivo: 'Ventas_${DateTime.now().toIso8601String().split('T')[0]}',
)
```
**Características:**
- ✅ Exporta Ventas, Gastos, Clientes, Productos
- ✅ Reporte resumido con análisis financiero
- ✅ Botón reutilizable en todas las páginas
- ✅ Indicador de carga durante descarga
- ✅ Compatible con Web, Android e iOS
- ✅ Archivos con fecha automática

**Archivos generados:**
- `Ventas_YYYY-MM-DD.xlsx` - Transacciones completas
- `Gastos_YYYY-MM-DD.xlsx` - Registro de gastos
- `Productos_YYYY-MM-DD.xlsx` - Inventario
- `Reporte_YYYY-MM-DD.xlsx` - Análisis financiero

Ver: [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md)

### 2. RealTimeService ✅
```dart
// Escuchar cambios en vivo
final ventasStream = ref.watch(ventasStreamProvider(companyId));
```
Ver: [QUICK_START.md](QUICK_START.md#1️⃣-datos-en-vivo-realtimeservice)

### 3. ExportService ✅
```dart
// Exportar a CSV/JSON
final csv = ExportService.exportarVentasCSV(ventas);
```
Ver: [QUICK_START.md](QUICK_START.md#2️⃣-descargar-datos-exportservice)

### 4. NotificacionService ✅
```dart
// Crear alertas
final notif = NotificacionService.crearNotificacionVenta(...);
```
Ver: [QUICK_START.md](QUICK_START.md#3️⃣-alertas-notificacionservice)

### 5. SyncService ✅
```dart
// Funcionar offline
syncService.agregarAQueue('sales', 'insert', venta.toJson());
```
Ver: [QUICK_START.md](QUICK_START.md#4️⃣-offline-syncservice)

### 6. PermissionService ✅
```dart
// Validar acceso
if (await permissionService.puedeCrear('sales')) { ... }
```
Ver: [QUICK_START.md](QUICK_START.md#5️⃣-permisos-permissionservice)

## 🔧 Comandos Útiles

```bash
# Instalar dependencias
flutter pub get

# Analizar código
dart analyze lib/src/

# Ejecutar tests
flutter test

# Compilar
flutter build apk --release

# Limpiar
flutter clean
```

## 📋 Base de Datos (Supabase)

**10 Tablas:**
- `companies` - Empresas (multi-tenancy)
- `users` - Usuarios + roles
- `roles` - 4 roles predefinidos
- `permisos` - 18 permisos
- `role_permisos` - Mapeo rol→permiso
- `products` - Inventario
- `customers` - Clientes CRM
- `sales` - Ventas
- `expenses` - Gastos
- `audit_logs` - Auditoría automática

**Seguridad:**
- 13 políticas RLS
- 8+ triggers automáticos
- Aislamiento por empresa
- Auditoría completa

Ver: [EJECUTAR_SCHEMA.md](EJECUTAR_SCHEMA.md)

## 📊 Exportación a Excel (Nuevo)

### Características principales
- **Exportación Multi-formato:** Ventas, Gastos, Productos, Clientes
- **Reporte Financiero:** Dashboard exporta resumen con análisis
- **Interfaz Amigable:** Botones con indicador de carga
- **Compatibilidad:** Web (descarga automática), Mobile (almacenamiento)
- **Documentación:** Guía completa en [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md)

### Uso rápido
```dart
// En cualquier página, usa el ExportButton
ExportButton(
  label: 'Exportar',
  data: _tusDatos,
  tipoExportacion: 'ventas', // 'gastos', 'clientes', 'productos'
  nombreArchivo: 'MiArchivo_${DateTime.now().toIso8601String().split('T')[0]}',
)
```

### Archivos generados
```
Ventas_2025-12-12.xlsx       ← Todas las transacciones
Gastos_2025-12-12.xlsx       ← Registro de gastos
Productos_2025-12-12.xlsx    ← Inventario
Reporte_2025-12-12.xlsx      ← Análisis financiero
```

Ver documentación completa: [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md)
