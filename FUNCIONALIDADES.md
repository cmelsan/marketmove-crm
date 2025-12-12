# 📚 Funcionalidades Completas de MarketMove CRM

**Última Actualización:** 12 Diciembre 2025  
**Versión:** 1.0.0  
**Estado:** ✅ 97% Completada

---

## 📋 Tabla de Contenidos

1. [Autenticación y Seguridad](#autenticación-y-seguridad)
2. [Gestión de Ventas](#gestión-de-ventas)
3. [Control de Gastos](#control-de-gastos)
4. [Gestión de Inventario](#gestión-de-inventario)
5. [Dashboard y Reportes](#dashboard-y-reportes)
6. [Exportación de Datos](#exportación-de-datos)
7. [Sistema de Permisos](#sistema-de-permisos)
8. [Características Avanzadas](#características-avanzadas)

---

## 🔐 Autenticación y Seguridad

### 1. Sistema de Autenticación
**Ubicación:** `lib/src/features/auth/`

#### Funcionalidades:
- ✅ **Registro por Email** - Crear cuenta con email y contraseña
- ✅ **Login** - Acceso seguro con Supabase Auth
- ✅ **Google OAuth** - Autenticación con cuenta Google
- ✅ **Recuperación de Contraseña** - Restablecimiento por email
- ✅ **Tokens JWT** - Sesiones seguras y persistentes
- ✅ **Cierre de Sesión** - Logout con confirmación

#### Código de ejemplo:
```dart
// Login
final user = await authService.login(email, password);

// Register
final newUser = await authService.register(email, password, fullName);

// Google Sign-In
final googleUser = await authService.signInWithGoogle();

// Logout
await authService.logout();
```

### 2. Sistema de Roles y Permisos
**Ubicación:** `lib/src/core/services/permission_service.dart`

#### Roles disponibles:
| Rol | Descripción | Permisos |
|-----|-------------|----------|
| **Superadmin** | Acceso total a todas las empresas | Todos (18+) |
| **Owner** | Propietario de empresa | Crear, leer, editar, eliminar dentro su empresa |
| **Empleado** | Vendedor/Staff | Solo lectura y crear ventas/gastos |
| **Gerente** | Gestión de área | Lectura, reportes, sin eliminación |

#### Permisos por módulo:
```
Ventas:        crear, leer, editar, eliminar, exportar
Gastos:        crear, leer, editar, autorizar, rechazar
Productos:     crear, leer, editar, eliminar
Clientes:      crear, leer, editar, eliminar
Reportes:      ver, exportar
Usuarios:      crear, editar, eliminar, asignar roles
```

#### Validación de permisos:
```dart
// Verificar si puede crear
if (await permissionService.puedeCrear('ventas')) {
  // Permitir crear venta
}

// Obtener rol actual
final rol = await permissionService.obtenerRolActual();

// Verificar permisos específicos
if (await permissionService.tienePermiso('exportar', 'reportes')) {
  // Mostrar botón de exportación
}
```

### 3. Multi-tenancy
**Aislamiento por empresa**

- Cada usuario pertenece a una `company_id`
- Las consultas se filtran automáticamente por empresa
- Los superadmins ven todas las empresas
- Imposible acceder a datos de otra empresa (RLS)

```dart
// Datos se filtran automáticamente por company_id del usuario
final ventasDelUsuario = await ventasService.obtenerVentas();
// Solo trae ventas de la empresa del usuario
```

---

## 💰 Gestión de Ventas

### 1. Registrar Ventas
**Página:** `lib/src/features/ventas/pages/ventas_list_page.dart`

#### Datos capturados:
- **Cliente** - Seleccionar de lista existente
- **Producto** - Seleccionar inventario disponible
- **Cantidad** - Número de unidades
- **Precio Unitario** - Se calcula automáticamente
- **Monto Total** - Se calcula automáticamente
- **Método de Pago** - Efectivo, Tarjeta, Transferencia
- **Estado** - Completada, Pendiente, Cancelada
- **Fecha** - Automática del sistema
- **Notas** - Comentarios adicionales

#### Funciones:
```dart
// Crear venta
await ventasService.crearVenta({
  'cliente_id': clienteId,
  'product_id': productoId,
  'cantidad': 5,
  'precio_unitario': 100.00,
  'monto': 500.00,
  'metodo_pago': 'tarjeta',
  'estado': 'completada',
  'notas': 'Venta exitosa'
});

// Obtener todas las ventas
final ventas = await ventasService.obtenerVentas();

// Buscar venta específica
final venta = await ventasService.obtenerVentaById(id);

// Actualizar venta
await ventasService.actualizarVenta(id, datos);

// Eliminar venta
await ventasService.eliminarVenta(id);
```

### 2. Filtrado y Búsqueda
- **Por estado** - Completadas, Pendientes, Canceladas
- **Por cliente** - Búsqueda por nombre
- **Por fecha** - Rango de fechas
- **Por monto** - Cantidad mínima y máxima
- **Por método de pago** - Efectivo, Tarjeta, Transferencia

### 3. Estadísticas de Ventas
- Total de ventas por período
- Promedio por transacción
- Venta más alta/baja
- Métodos de pago más usados
- Clientes con más compras

---

## 💸 Control de Gastos

### 1. Registrar Gastos
**Página:** `lib/src/features/gastos/pages/gastos_list_page.dart`

#### Datos capturados:
- **Descripción** - Qué se gastó
- **Monto** - Cantidad gastada
- **Categoría** - Servicios, Suministros, Mantenimiento, Capacitación, Otros
- **Método de Pago** - Efectivo, Tarjeta, Transferencia
- **Estado** - Pendiente, Aprobado, Rechazado
- **Fecha** - Automática del sistema
- **Notas** - Detalles adicionales

#### Categorías disponibles:
```
- Servicios (Internet, Telefonía, Seguros)
- Suministros (Papelería, Materiales)
- Mantenimiento (Reparaciones, Limpieza)
- Capacitación (Cursos, Entrenamientos)
- Transporte (Gasolina, Viáticos)
- Alquileres (Oficina, Almacén)
- Otros (Gastos varios)
```

#### Funciones:
```dart
// Crear gasto
await gastosService.crearGasto({
  'descripcion': 'Renta de oficina',
  'monto': 1500.00,
  'categoria': 'Alquileres',
  'metodo_pago': 'transferencia',
  'estado': 'aprobado',
  'notas': 'Pago mensual'
});

// Obtener gastos del usuario
final gastos = await gastosService.obtenerGastos();

// Filtrar por categoría
final gastosServicios = gastos.where((g) => g.categoria == 'Servicios');

// Obtener gastos del mes
final gastosMes = await gastosService.obtenerGastosDelMes();
```

### 2. Aprobación de Gastos
- Solo gerentes y owners pueden aprobar
- Flujo: Pendiente → Aprobado/Rechazado
- Auditoría automática de cambios
- Notificaciones al solicitante

### 3. Estadísticas de Gastos
- Total de gastos por período
- Gastos por categoría
- Gastos por método de pago
- Promedio diario/semanal/mensual
- Comparativa con períodos anteriores

---

## 📦 Gestión de Inventario

### 1. Gestionar Productos
**Página:** `lib/src/features/productos/pages/productos_list_page.dart`

#### Datos capturados:
- **Nombre** - Nombre del producto
- **SKU** - Código único de producto
- **Descripción** - Características y detalles
- **Categoría** - Clasificación (Electrónica, Accesorios, etc.)
- **Precio** - Precio de venta
- **Stock** - Cantidad disponible
- **Costo** - Precio de compra (para márgenes)

#### Funciones:
```dart
// Crear producto
await productosService.crearProducto({
  'nombre': 'Laptop Dell XPS 13',
  'sku': 'DELL-XPS-13',
  'descripcion': 'Ultraportátil 13 pulgadas',
  'precio': 1299.99,
  'stock': 5,
  'categoria': 'Electrónica',
  'costo': 900.00
});

// Obtener productos
final productos = await productosService.obtenerProductos();

// Actualizar stock
await productosService.actualizarStock(productoId, nuevaCantidad);

// Buscar por categoría
final electronicos = productos.where((p) => p.categoria == 'Electrónica');
```

### 2. Control de Stock
- **Alertas de Stock Bajo** - Notificaciones cuando stock < 10
- **Historial de Movimientos** - Registro de cambios
- **Valoración de Inventario** - Stock × Precio
- **Margen de Ganancia** - (Precio - Costo) / Precio

### 3. Categorización
- Crear/editar categorías
- Filtrar por categoría
- Estadísticas por categoría

### 4. Estadísticas de Inventario
- Productos más vendidos
- Productos de lento movimiento
- Valor total de inventario
- Rotación de inventario
- Margen promedio por producto

---

## 📊 Dashboard y Reportes

### 1. Dashboard Principal
**Página:** `lib/src/features/resumen/pages/dashboard_page.dart`

#### Información mostrada:
```
┌─────────────────────────────────────┐
│  BIENVENIDO, [NOMBRE]              │
│  Tu Rol: [ROL] | Empresa: [EMPRESA]│
└─────────────────────────────────────┘

┌─────────────┬─────────────┬─────────────┐
│ MIS VENTAS  │ MIS GASTOS  │   INGRESOS  │
│     45      │     12      │  S/ 15,450  │
└─────────────┴─────────────┴─────────────┘

┌──────────────────────────────────────┐
│        MI RESUMEN PERSONAL            │
├──────────────────────────────────────┤
│ Total Ingresos:    S/ 45,890.50      │
│ Total Gastos:      S/  8,230.00      │
│ Ganancia Neta:     S/ 37,660.50      │
│ Margen:            82.07%            │
└──────────────────────────────────────┘

┌──────────────────────────────────────┐
│    HOY VS AYER                       │
├──────────────────────────────────────┤
│ Ventas Hoy:        S/ 2,340.00       │
│ Gastos Hoy:        S/   320.00       │
│ Cambio:            +15.3%            │
└──────────────────────────────────────┘

┌──────────────────────────────────────┐
│  ACCESO RÁPIDO                       │
├──────────────────────────────────────┤
│ [Nuevas Ventas] [Registrar Gasto]   │
│ [Ver Productos] [Mis Clientes]      │
└──────────────────────────────────────┘
```

#### Funciones:
```dart
// Obtener datos del dashboard
final resumen = await resumenService.obtenerResumen(companyId);

// Obtener ventas del día
final ventasHoy = await resumenService.obtenerVentasDelDia();

// Obtener gastos del mes
final gastosMes = await resumenService.obtenerGastosDelMes();

// Comparar períodos
final comparativa = await resumenService.compararPeriodos(fecha1, fecha2);
```

### 2. Gráficos Disponibles
- **Gráfico de Ventas** - Tendencia mensual
- **Gráfico de Gastos** - Por categoría (pie)
- **Flujo de Caja** - Ingresos vs Egresos
- **Top Productos** - Los más vendidos
- **Top Clientes** - Los que más compran

### 3. Reportes
- **Reporte de Ventas** - Período customizable
- **Reporte de Gastos** - Por categoría
- **Reporte de Inventario** - Stock actual
- **Reporte Financiero** - P&L (Profit & Loss)

---

## 📥 Exportación de Datos

### 1. ExcelExportService
**Ubicación:** `lib/src/shared/services/excel_export_service.dart`

#### Tipos de exportación:
- **Ventas** - Todas las transacciones con detalles completos
- **Gastos** - Registro de gastos con categorías
- **Productos** - Inventario completo con precios
- **Clientes** - Listado de clientes
- **Reportes** - Análisis financiero resumido

#### Formato de archivos:
```
Ventas_2025-12-12.xlsx
├─ ID
├─ Empresa
├─ Vendedor
├─ Producto
├─ Cliente
├─ Cantidad
├─ Precio Unitario
├─ Monto Total
├─ Método de Pago
├─ Estado
└─ Fecha

Gastos_2025-12-12.xlsx
├─ ID
├─ Empresa
├─ Usuario
├─ Descripción
├─ Monto
├─ Categoría
├─ Método de Pago
├─ Estado
├─ Fecha
└─ Notas

Productos_2025-12-12.xlsx
├─ ID
├─ Nombre
├─ Descripción
├─ SKU
├─ Precio
├─ Stock
├─ Categoría
└─ Fecha Creación

Reporte_2025-12-12.xlsx
├─ VENTAS
│  ├─ Total Ventas
│  ├─ Número de Transacciones
│  └─ Promedio por Venta
├─ GASTOS
│  ├─ Total Gastos
│  ├─ Número de Gastos
│  └─ Promedio por Gasto
└─ UTILIDAD
   ├─ Utilidad Neta
   └─ Margen (%)
```

#### Uso:
```dart
// Exportar ventas
await ExcelExportService.exportVentasToExcel(
  ventas,
  nombreArchivo: 'Ventas_${DateTime.now().toIso8601String().split('T')[0]}'
);

// Exportar con widget
ExportButton(
  label: 'Exportar',
  data: _ventas,
  tipoExportacion: 'ventas',
  nombreArchivo: 'MisVentas',
  onSuccess: () => ScaffoldMessenger.of(context).showSnackBar(...),
  onError: (error) => print('Error: $error'),
)
```

### 2. Características de Exportación
- ✅ **Automática** - Fecha en nombre de archivo
- ✅ **Indicador de Carga** - Botón con progreso
- ✅ **Notificaciones** - Éxito/error automático
- ✅ **Compatible Multi-plataforma** - Web, Android, iOS
- ✅ **Archivos Estructurados** - Excel profesional

---

## 🔑 Sistema de Permisos

### 1. Matriz de Permisos

| Rol | Crear Ventas | Crear Gastos | Editar Productos | Autorizar Gastos | Eliminar Datos | Exportar |
|-----|:---:|:---:|:---:|:---:|:---:|:---:|
| Superadmin | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Owner | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Empleado | ✅ | ✅ | ❌ | ❌ | ❌ | ✅ |
| Gerente | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ |

### 2. Validación en Tiempo Real
```dart
// Verificar permisos antes de mostrar botones
if (await permissionService.puedeEditar('productos')) {
  // Mostrar botón editar
}

// Proteger endpoints
if (!await permissionService.puedeEliminar('ventas')) {
  throw Exception('Sin permiso para eliminar');
}
```

### 3. Auditoría Automática
- Quién hizo qué
- Cuándo lo hizo
- Qué cambió
- Desde qué IP/dispositivo

---

## 🚀 Características Avanzadas

### 1. Datos en Tiempo Real (RealTimeService)
```dart
// Escuchar cambios en vivo
final ventasStream = ref.watch(ventasStreamProvider(companyId));

ventasStream.when(
  data: (ventas) => ListView(...),
  loading: () => CircularProgressIndicator(),
  error: (err, stack) => Text('Error: $err'),
);
```

**Casos de uso:**
- Actualizar dashboard cuando hay nueva venta
- Notificar si stock bajo
- Sincronizar en múltiples dispositivos

### 2. Sincronización Offline (SyncService)
```dart
// Agregar a cola si no hay conexión
if (!isConnected) {
  await syncService.agregarAQueue('ventas', 'insert', ventaData);
} else {
  await ventasService.crearVenta(ventaData);
}

// Sincronizar cuando hay conexión
await syncService.sincronizarQueue();
```

### 3. Sistema de Notificaciones
```dart
// Crear notificación
await notificacionService.crearNotificacion(
  titulo: 'Stock Bajo',
  mensaje: 'Laptop Dell está en stock bajo (3 unidades)',
  tipo: 'alerta',
  usuarioId: usuarioId,
);

// Marcar como leída
await notificacionService.marcarComoLeida(notificacionId);
```

### 4. Búsqueda Avanzada
- **Full-text search** - Buscar en múltiples campos
- **Filtros combinados** - Y/O lógicos
- **Búsqueda por fecha** - Rangos de fechas
- **Búsqueda por rango** - Montos mínimo/máximo

### 5. Paginación
```dart
// Obtener 20 ventas por página
final ventasPage1 = await ventasService.obtenerVentasPaginadas(
  page: 1,
  pageSize: 20,
);
```

### 6. Ordenamiento
```dart
// Ordenar por fecha descendente
final ventasOrdenadas = ventas.sorted((a, b) => b.fecha.compareTo(a.fecha));

// Ordenar por monto
final ventasMontos = ventas.sorted((a, b) => b.monto.compareTo(a.monto));
```

---

## 📱 Interfaz de Usuario

### 1. Temas
- **Light Mode** - Modo claro (predeterminado)
- **Dark Mode** - Modo oscuro (opcional)
- **Colores por Rol** - Indicador visual del rol

### 2. Responsividad
- ✅ Funciona en teléfonos
- ✅ Funciona en tablets
- ✅ Funciona en web (desktop)
- ✅ Adaptación automática

### 3. Navegación
```
/login                    Pantalla de login
/dashboard                Dashboard principal
/ventas                   Lista de ventas
/ventas/nueva             Formulario nueva venta
/gastos                   Lista de gastos
/gastos/nuevo             Formulario nuevo gasto
/productos                Lista de productos
/productos/nuevo          Formulario nuevo producto
/clientes                 Lista de clientes
/reportes                 Reportes y análisis
```

---

## 🔒 Seguridad

### 1. Autenticación
- ✅ Contraseñas hasheadas (bcrypt)
- ✅ JWT tokens con expiración
- ✅ Refresh tokens seguros
- ✅ Session timeout

### 2. Row Level Security (RLS)
```sql
-- Usuarios solo ven datos de su empresa
CREATE POLICY "users_see_own_company"
  ON sales FOR SELECT
  USING (company_id = (
    SELECT company_id FROM users WHERE id = auth.uid()
  ));
```

### 3. Validación de Datos
- ✅ Validación en cliente (Flutter)
- ✅ Validación en servidor (Supabase)
- ✅ Sanitización de inputs
- ✅ Prevención de SQL injection

### 4. Auditoría
- ✅ Log de cambios automático
- ✅ Quién, qué, cuándo
- ✅ Valores antes/después
- ✅ Búsqueda de auditoría

---

## 📞 Soporte y Ayuda

### Documentación
- [README.md](README.md) - Overview del proyecto
- [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md) - Guía de exportación
- [QUICK_START.md](QUICK_START.md) - Ejemplos de código

### Contacto
- Issues: Crear en GitHub
- Email: support@marketmove.com

---

## ✅ Checklist de Funcionalidades

### Autenticación
- [x] Login por email
- [x] Registro de usuarios
- [x] Google OAuth
- [x] Recuperación de contraseña
- [x] Cierre de sesión

### Ventas
- [x] Crear ventas
- [x] Editar ventas
- [x] Eliminar ventas
- [x] Ver detalles
- [x] Filtrar por estado
- [x] Buscar por cliente
- [x] Exportar a Excel

### Gastos
- [x] Crear gastos
- [x] Editar gastos
- [x] Eliminar gastos
- [x] Autorizar/rechazar
- [x] Filtrar por categoría
- [x] Exportar a Excel

### Productos
- [x] Crear productos
- [x] Editar productos
- [x] Eliminar productos
- [x] Actualizar stock
- [x] Categorizar
- [x] Exportar a Excel

### Dashboard
- [x] Resumen personal
- [x] Gráficos
- [x] Estadísticas
- [x] Reportes
- [x] Exportar reporte

### Exportación
- [x] Excel ventas
- [x] Excel gastos
- [x] Excel productos
- [x] Excel reportes
- [x] Botones intuitivos
- [x] Indicador de carga

### Seguridad
- [x] Roles y permisos
- [x] RLS en BD
- [x] Validación de datos
- [x] Auditoría
- [x] Multi-tenancy

---

**Versión:** 1.0.0  
**Última actualización:** 12 Diciembre 2025  
**Mantenido por:** Equipo de Desarrollo MarketMove
