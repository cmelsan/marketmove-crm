# 📊 MarketMove CRM - Sistema de Gestión de Negocios

> Una aplicación Flutter profesional y completa para gestión integral de empresas con autenticación segura, gestión de ventas, control de gastos, inventario de productos y reportes avanzados con exportación a Excel.

![Flutter](https://img.shields.io/badge/Flutter-3.10.1-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0-blue?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/Status-Production-brightgreen)

**Versión:** 1.0.0  
**Última Actualización:** 12 Diciembre 2025  
**Estado:** ✅ Completado y en producción

---

## 🎯 Descripción General

MarketMove CRM es una solución empresarial moderna construida con **Flutter** y **Supabase**, diseñada para pequeñas y medianas empresas que necesitan:

- 📈 Gestionar ventas de forma profesional
- 💰 Controlar y analizar gastos
- 📦 Administrar inventario de productos
- 👥 Manejar múltiples empresas (multi-tenancy)
- 📊 Generar reportes y análisis
- 🔐 Seguridad basada en roles y permisos
- 💾 Exportación de datos a Excel

---

## ✨ Características Principales

### 🔐 **Autenticación y Seguridad**
```
✅ Login/Registro con Supabase Auth
✅ Autenticación con Google OAuth 2.0
✅ Sistema de 4 Roles (Superadmin, Owner, Gerente, Empleado)
✅ Control granular de permisos (18+ permisos)
✅ Row Level Security (RLS) en todas las tablas
✅ Auditoría automática de todas las acciones
✅ Recuperación de contraseña por email
✅ Sesiones seguras con JWT
```

### 📈 **Gestión de Ventas**
```
✅ Registro detallado de cada transacción
✅ Información: Cliente, Producto, Cantidad, Monto, Método Pago
✅ Estados personalizados (Pendiente, Completado, Cancelado)
✅ Filtrado avanzado por empresa, vendedor, estado, fechas
✅ Estadísticas en tiempo real (Total, Promedio, Tendencias)
✅ Exportación a Excel con formato profesional
✅ Búsqueda y ordenamiento
```

### 💸 **Control de Gastos**
```
✅ Categorización de gastos
✅ Aprobación según roles
✅ Múltiples métodos de pago
✅ Análisis por categoría
✅ Alertas de presupuesto
✅ Exportación detallada a Excel
✅ Notas y comentarios
```

### 📦 **Gestión de Inventario**
```
✅ Registro de productos con SKU
✅ Control de stock en tiempo real
✅ Precios y márgenes de ganancia
✅ Categorización automática
✅ Alertas de stock bajo
✅ Histórico de cambios
✅ Exportación de catálogo
```

### 📊 **Dashboard y Reportes**
```
✅ Resumen financiero en tiempo real
✅ KPIs principales (ingresos, gastos, margen)
✅ Gráficos interactivos con FlChart
✅ Análisis de rentabilidad
✅ Reportes por período
✅ Exportación de reportes a Excel
```

### 💾 **Exportación a Excel (✨ NUEVO)**
```
✅ Exportación de Ventas (todas las columnas)
✅ Exportación de Gastos (detalles completos)
✅ Exportación de Productos (catálogo)
✅ Exportación de Reportes Financieros
✅ Nombres automáticos con fecha (Ventas_2025-12-12.xlsx)
✅ Compatible con Web, Android, iOS
✅ Widget reutilizable en todas las páginas
```

### 👥 **Multi-Tenancy**
```
✅ Soporte para múltiples empresas
✅ Aislamiento completo de datos por empresa
✅ Usuarios asignados a empresas específicas
✅ Permisos independientes por empresa
```

---

## 🏗️ Arquitectura Técnica

### Stack Completo

```
┌─────────────────────────────────────────────────────────┐
│              FRONTEND (Flutter 3.10.1)                  │
│    UI/Material Design • Navigation • State Management   │
└─────────────────┬───────────────────────────────────────┘
                  │
        ┌─────────┴─────────┐
        ▼                   ▼
┌──────────────────┐  ┌─────────────────────────┐
│  GoRouter 13.0   │  │  Riverpod 2.4.0         │
│  Navigation      │  │  State Management       │
└──────────────────┘  └─────────────────────────┘
        │                   │
        └─────────┬─────────┘
                  ▼
┌─────────────────────────────────────────────────────────┐
│            SERVICES & BUSINESS LOGIC LAYER              │
│  • ExcelExportService      ✨ NUEVO                     │
│  • AuthService                                          │
│  • VentasService / GastosService / ProductosService    │
│  • PermissionService (RBAC)                            │
│  • NotificacionService                                 │
│  • RealtimeService                                     │
│  • SyncService (Offline)                               │
│  • ApiService (HTTP)                                   │
└─────────────────┬───────────────────────────────────────┘
                  │
┌─────────────────┴───────────────────────────────────────┐
│  BACKEND (Supabase PostgreSQL + Auth)                   │
│  • 10 Tablas                                            │
│  • 13 Políticas RLS                                     │
│  • 8+ Triggers Automáticos                             │
│  • Auditoría Completa                                  │
│  • JWT Authentication                                   │
└─────────────────────────────────────────────────────────┘
```

### Dependencias Principales

| Librería | Versión | Propósito |
|----------|---------|-----------|
| `flutter_riverpod` | 2.4.0 | Estado reactivo |
| `go_router` | 13.0.0 | Navegación con tipo seguro |
| `supabase_flutter` | 2.0.0 | Backend (Auth + DB + Storage) |
| `dio` | 5.3.0 | Cliente HTTP |
| `excel` | 2.0.0 | Generación de Excel ✨ |
| `fl_chart` | 0.66.0 | Gráficos interactivos |
| `google_sign_in` | 6.1.0 | OAuth con Google |
| `flutter_dotenv` | 5.1.0 | Variables de entorno |
| `intl` | 0.19.0 | Internacionalización |

---

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                              # Punto de entrada + Supabase init
│
└── src/
    ├── core/                              # Lógica principal
    │   └── services/
    │       ├── supabase_service.dart      # Cliente Supabase
    │       ├── permission_service.dart    # Control RBAC
    │       ├── realtime_service.dart      # Datos en vivo
    │       ├── sync_service.dart          # Sincronización offline
    │       ├── notificacion_service.dart  # Sistema de alertas
    │       └── export_service.dart        # Exportación CSV/JSON
    │
    ├── features/                          # Módulos funcionales
    │   ├── auth/                          # Autenticación
    │   │   ├── pages/
    │   │   │   ├── login_page.dart
    │   │   │   ├── register_page.dart
    │   │   │   ├── clientes_list_page.dart
    │   │   │   └── cliente_form_page.dart
    │   │   ├── models/
    │   │   │   ├── auth_user.dart
    │   │   │   └── credentials.dart
    │   │   ├── repositories/
    │   │   │   └── auth_repository.dart
    │   │   ├── services/
    │   │   │   └── auth_service.dart
    │   │   └── auth_feature.dart
    │   │
    │   ├── ventas/                        # Gestión de Ventas
    │   │   ├── pages/
    │   │   │   ├── ventas_list_page.dart  # Lista + Exportar ✨
    │   │   │   └── venta_form_page.dart
    │   │   ├── models/
    │   │   │   └── venta.dart
    │   │   ├── repositories/
    │   │   │   └── ventas_repository.dart
    │   │   ├── services/
    │   │   │   └── ventas_service.dart
    │   │   └── ventas_feature.dart
    │   │
    │   ├── gastos/                        # Control de Gastos
    │   │   ├── pages/
    │   │   │   ├── gastos_list_page.dart  # Lista + Exportar ✨
    │   │   │   └── gasto_form_page.dart
    │   │   ├── models/
    │   │   │   └── gasto.dart
    │   │   ├── repositories/
    │   │   │   └── gastos_repository.dart
    │   │   ├── services/
    │   │   │   └── gastos_service.dart
    │   │   └── gastos_feature.dart
    │   │
    │   ├── productos/                     # Gestión de Inventario
    │   │   ├── pages/
    │   │   │   ├── productos_list_page.dart # Lista + Exportar ✨
    │   │   │   └── producto_form_page.dart
    │   │   ├── models/
    │   │   │   └── producto.dart
    │   │   ├── repositories/
    │   │   │   └── productos_repository.dart
    │   │   ├── services/
    │   │   │   └── productos_service.dart
    │   │   └── productos_feature.dart
    │   │
    │   └── resumen/                       # Dashboard y Reportes
    │       ├── pages/
    │       │   └── dashboard_page.dart    # Dashboard + Exportar Reporte ✨
    │       ├── models/
    │       │   └── dashboard_stats.dart
    │       ├── repositories/
    │       │   └── resumen_repository.dart
    │       ├── services/
    │       │   └── resumen_service.dart
    │       └── resumen_feature.dart
    │
    └── shared/                            # Componentes reutilizables
        ├── config/
        │   └── app_config.dart            # Configuración global
        ├── exceptions/
        │   └── app_exceptions.dart        # Excepciones personalizadas
        ├── extensions/
        │   ├── num_extensions.dart
        │   └── string_extensions.dart
        ├── models/                        # Modelos compartidos
        │   ├── user.dart
        │   ├── company.dart
        │   ├── customer.dart
        │   ├── role.dart
        │   ├── permission.dart
        │   ├── audit_log.dart
        │   └── models.dart
        ├── navigation/
        │   └── router_config.dart         # GoRouter + autenticación
        ├── providers/                     # Riverpod Providers
        │   ├── auth_providers.dart
        │   ├── ventas_providers.dart
        │   ├── gastos_providers.dart
        │   ├── productos_providers.dart
        │   ├── resumen_providers.dart
        │   └── providers.dart
        ├── services/                      # Servicios compartidos
        │   ├── api_service.dart           # Cliente HTTP
        │   ├── excel_export_service.dart  # Exportación Excel ✨ NUEVO
        │   └── services.dart
        ├── theme/
        │   └── app_theme.dart             # Tema Material Design
        ├── utils/
        │   ├── app_constants.dart
        │   ├── app_logger.dart
        │   └── app_utils.dart
        └── widgets/                       # Widgets reutilizables
            ├── app_button.dart
            ├── export_button.dart         # Botón exportación ✨ NUEVO
            ├── splash_screen.dart
            └── widgets.dart
```

---

## 🔐 Sistema de Seguridad

### Roles y Permisos (RBAC)

| Rol | Crear | Leer | Editar | Eliminar | Reportes | Admin | Función |
|-----|:-----:|:----:|:------:|:--------:|:--------:|:-----:|---------|
| **Superadmin** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | Control total |
| **Owner** | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | Gerente de empresa |
| **Gerente** | ✅ | ✅ | ⚠️ | ❌ | ✅ | ❌ | Gestión de área |
| **Empleado** | ⚠️ | ✅ | ⚠️ | ❌ | ❌ | ❌ | Vendedor/Staff |

### Row Level Security (RLS) - Base de Datos

Todas las tablas tienen políticas RLS activadas:

| Tabla | Políticas | Descripción |
|-------|-----------|-------------|
| `ventas` | 4 | Visible solo para usuarios de la empresa |
| `gastos` | 3 | Visible solo para usuarios aprobados |
| `productos` | 2 | Visible para toda la empresa |
| `usuarios` | 3 | Visible solo para su perfil |
| `empresas` | 2 | Visible para miembros |
| `audit_logs` | 1 | Visible solo para auditoría |

---

## 🚀 Inicio Rápido

### Requisitos Previos

- **Flutter:** 3.10.1 o superior
- **Dart:** 3.0 o superior
- **Git:** Última versión
- **Cuenta Supabase:** [Crear gratis](https://supabase.com)
- **Navegador:** Chrome, Edge, Firefox (para desarrollo web)

### Pasos de Instalación

#### 1. Clonar el Repositorio

```bash
git clone https://github.com/cmelsan/marketmove-crm.git
cd marketmove-crm
```

#### 2. Instalar Dependencias

```bash
flutter pub get
```

#### 3. Configurar Variables de Entorno (Opcional)

```bash
# Crear archivo .env desde ejemplo
cp .env.example .env

# Editar .env con tus credenciales
nano .env
```

Las credenciales ya están embedidas en `lib/main.dart` para desarrollo.

#### 4. Ejecutar la Aplicación

**En Web (Edge):**
```bash
flutter run -d edge
```

**En Web (Chrome):**
```bash
flutter run -d chrome
```

**En Android:**
```bash
flutter run -d <device_id>
```

**En iOS:**
```bash
cd ios
pod install
cd ..
flutter run -d <device_id>
```

---

## 🔑 Credenciales de Demostración

### URL Supabase
```
https://pigjazqghcgrfpayhsgw.supabase.co
```

### Usuarios de Prueba

| Email | Contraseña | Rol |
|-------|-----------|-----|
| `superadmin@marketmove.com` | `Admin123!` | Superadmin |
| `owner@marketmove.com` | `Owner123!` | Owner |
| `gerente@marketmove.com` | `Gerente123!` | Gerente |
| `empleado@marketmove.com` | `Empleado123!` | Empleado |

### También puedes registrarte nuevamente con:
- Email personalizado
- Contraseña segura (8+ caracteres)
- Google OAuth

> ⚠️ **Nota de Seguridad:** En producción, usar variables de entorno y secretos seguros. Las credenciales aquí son solo para desarrollo/demo.

---

## 📊 Exportación a Excel

### Características

- ✅ **4 Tipos de exportación:** Ventas, Gastos, Productos, Reportes
- ✅ **Nombres automáticos:** `Ventas_2025-12-12.xlsx`
- ✅ **Formatos profesionales:** Encabezados, colores, números
- ✅ **Multi-plataforma:** Web (descarga), Mobile (almacenamiento)
- ✅ **Widget reutilizable:** `ExportButton` en todas las páginas

### Uso en el Código

```dart
// En Ventas Page
ExportButton(
  label: 'Exportar',
  icon: Icons.download,
  data: _ventas,
  tipoExportacion: 'ventas',
  nombreArchivo: 'mis_ventas',
  onSuccess: () => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Exportación exitosa!')),
  ),
)

// En Dashboard
ElevatedButton(
  onPressed: _exportarReporte,
  child: const Text('Reportes'),
)
```

### Archivos Generados

| Tipo | Nombre | Columnas |
|------|--------|----------|
| Ventas | `Ventas_YYYY-MM-DD.xlsx` | ID, Empresa, Vendedor, Producto, Cliente, Cantidad, Precio, Monto, Método Pago, Estado, Fecha |
| Gastos | `Gastos_YYYY-MM-DD.xlsx` | ID, Empresa, Usuario, Descripción, Monto, Categoría, Método Pago, Estado, Fecha, Notas |
| Productos | `Productos_YYYY-MM-DD.xlsx` | ID, Nombre, Descripción, SKU, Precio, Stock, Categoría, Fecha Creación |
| Reportes | `Reporte_YYYY-MM-DD.xlsx` | Resumen: Total Ventas, Gastos, Utilidad Neta, Margen % |

---

## 📚 Base de Datos

### Tablas Principales

```sql
-- Estructura simplificada
CREATE TABLE empresas (
  id UUID PRIMARY KEY,
  nombre TEXT,
  rfc TEXT,
  created_at TIMESTAMP
);

CREATE TABLE usuarios (
  id UUID PRIMARY KEY (FK auth.users),
  empresa_id UUID (FK empresas),
  nombre TEXT,
  rol TEXT,
  activo BOOLEAN
);

CREATE TABLE ventas (
  id UUID PRIMARY KEY,
  empresa_id UUID (FK),
  vendedor_id UUID (FK),
  cliente TEXT,
  monto_total DECIMAL,
  estado TEXT,
  created_at TIMESTAMP
);

CREATE TABLE gastos (
  id UUID PRIMARY KEY,
  empresa_id UUID (FK),
  usuario_id UUID (FK),
  descripcion TEXT,
  monto DECIMAL,
  categoria TEXT,
  created_at TIMESTAMP
);

CREATE TABLE productos (
  id UUID PRIMARY KEY,
  empresa_id UUID (FK),
  nombre TEXT,
  sku TEXT,
  precio DECIMAL,
  stock INTEGER,
  created_at TIMESTAMP
);

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY,
  usuario_id UUID (FK),
  tabla TEXT,
  operacion TEXT (INSERT/UPDATE/DELETE),
  timestamp TIMESTAMP
);
```

### Ver Schema Completo

Ver [SUPABASE_SCHEMA.sql](SUPABASE_SCHEMA.sql) para la estructura completa con:
- Todos los campos y tipos
- Triggers automáticos
- Índices de rendimiento
- Relaciones completas

---

## 🧪 Checklist de Funcionalidades

**Autenticación:**
- ✅ Login/Register
- ✅ Google OAuth
- ✅ Recuperación de contraseña
- ✅ Sesiones seguras

**Gestión de Datos:**
- ✅ CRUD Ventas
- ✅ CRUD Gastos
- ✅ CRUD Productos
- ✅ CRUD Clientes

**Reportes:**
- ✅ Dashboard con KPIs
- ✅ Gráficos interactivos
- ✅ Exportación a Excel (✨ NUEVO)
- ✅ Estadísticas por período

**Seguridad:**
- ✅ Autenticación Supabase
- ✅ Roles y permisos RBAC
- ✅ Row Level Security (RLS)
- ✅ Auditoría completa

**Características Avanzadas:**
- ✅ Multi-tenancy
- ✅ Datos en tiempo real
- ✅ Sincronización offline
- ✅ Notificaciones

---

## 🐛 Troubleshooting

### Error: "Supabase no inicializado"

**Solución:**
```dart
// En main.dart, asegurate que Supabase se inicializa antes de runApp()
await Supabase.initialize(
  url: supabaseUrl,
  anonKey: supabaseAnonKey,
);
```

### Error: "Permisos insuficientes"

**Verificar:**
1. Rol del usuario en BD (tabla `usuarios.rol`)
2. Políticas RLS en Supabase Console
3. Usuario está en la empresa correcta (`empresa_id`)

### Excel no se descarga en Web

**Solución:**
- Permite descargas en el navegador
- Verifica que `ExcelExportService` usa `html.Blob` correctamente
- Revisa la consola del navegador (F12)

### Datos desactualizados en tiempo real

**Solución:**
- Reinicia la aplicación
- Verifica conexión a internet
- Comprueba que `RealtimeService` está inicializado

---

## 📖 Documentación Adicional

| Archivo | Contenido | Tiempo |
|---------|-----------|--------|
| [FUNCIONALIDADES.md](FUNCIONALIDADES.md) | Descripción detallada de cada feature (400+ líneas) | 30 min |
| [EXPORT_EXCEL_GUIDE.md](EXPORT_EXCEL_GUIDE.md) | Guía completa de exportación | 15 min |
| [SUPABASE_SCHEMA.sql](SUPABASE_SCHEMA.sql) | Script completo de base de datos | 10 min |
| [RLS_SECURITY.sql](RLS_SECURITY.sql) | Políticas de seguridad RLS | 10 min |
| [CREAR_USUARIOS_CON_ROLES.sql](CREAR_USUARIOS_CON_ROLES.sql) | Script para crear usuarios de prueba | 5 min |
| [QUICK_START_3TIER.md](QUICK_START_3TIER.md) | Guía de inicio rápido (3 capas) | 15 min |
| [EJEMPLOS_EXPORT_INTEGRACION.dart](EJEMPLOS_EXPORT_INTEGRACION.dart) | Ejemplos de código para integrar export | 10 min |

---

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:

1. **Fork** el proyecto
2. Crea una rama para tu feature: `git checkout -b feature/AmazingFeature`
3. **Commit** tus cambios: `git commit -m 'Add some AmazingFeature'`
4. **Push** a la rama: `git push origin feature/AmazingFeature`
5. Abre un **Pull Request**

---

## 📜 Licencia

Este proyecto está bajo licencia **MIT**. Ver [LICENSE](LICENSE) para más detalles.

---

## 👤 Autor

**Claudia Mellado Sánchez**

- 🐙 GitHub: [@cmelsan](https://github.com/cmelsan)
- 💌 Email: melladosanchezclaudia@gmail.com
- 🌐 Repositorio: [marketmove-crm](https://github.com/cmelsan/marketmove-crm)

---

## 🔗 Enlaces Útiles

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Supabase Docs](https://supabase.com/docs)
- [Riverpod Guide](https://riverpod.dev)
- [GoRouter Documentation](https://pub.dev/packages/go_router)
- [FlChart Examples](https://github.com/imagnext/fl_chart)

---

## 📈 Roadmap

### v1.0.0 ✅ (Actual)
- ✅ Autenticación y seguridad completa
- ✅ CRUD de ventas, gastos, productos
- ✅ Dashboard con gráficos
- ✅ Exportación a Excel (✨ NUEVO)
- ✅ Multi-tenancy y roles
- ✅ RLS y auditoría

### v1.1.0 (Próximo Q1 2026)
- [ ] Notificaciones push
- [ ] Importación de datos desde Excel
- [ ] Búsqueda avanzada con filtros mejorados
- [ ] Más tipos de gráficos
- [ ] Soporte para múltiples idiomas (i18n)

### v2.0.0 (Futuro Q2-Q3 2026)
- [ ] App móvil nativa optimizada
- [ ] Integración con sistemas de pago
- [ ] API REST pública
- [ ] Webhooks y automatizaciones
- [ ] Análisis predictivo con IA
- [ ] Sincronización avanzada offline

---

## 💡 Consejos para Desarrolladores

### Variables de Entorno
```bash
# Crear archivo .env para desarrollo local
SUPABASE_URL=tu_url_aqui
SUPABASE_ANON_KEY=tu_clave_aqui
```

### Debugging
```bash
# Ver logs detallados
flutter run -v

# Análisis de código
dart analyze lib/src/

# Ver advertencias de Flutter
flutter analyze --suggestions
```

### Performance
```bash
# Compilar release
flutter build apk --release    # Android
flutter build ipa --release    # iOS
flutter build web --release    # Web
```

---

## 📊 Estadísticas del Proyecto

- **Líneas de código Dart:** 5000+
- **Tablas en BD:** 10
- **Políticas RLS:** 13
- **Servicios implementados:** 8
- **Páginas de UI:** 9
- **Modelos de datos:** 10
- **Widgets reutilizables:** 20+
- **Documentación:** 8 archivos

---

**Última Actualización:** 12 Diciembre 2025  
**Versión Actual:** 1.0.0  
**Estado:** ✅ Production Ready

---

> 💬 ¿Preguntas? Abre un issue en GitHub o contacta al autor.

