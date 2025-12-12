-- ============================================================
-- 🗑️ BORRAR TODO - LIMPIAR COMPLETAMENTE LA BASE DE DATOS
-- ============================================================

-- 1. Eliminar tablas (en orden de dependencias)
DROP TABLE IF EXISTS public.audit_logs CASCADE;
DROP TABLE IF EXISTS public.sales CASCADE;
DROP TABLE IF EXISTS public.expenses CASCADE;
DROP TABLE IF EXISTS public.role_permisos CASCADE;
DROP TABLE IF EXISTS public.products CASCADE;
DROP TABLE IF EXISTS public.customers CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;
DROP TABLE IF EXISTS public.permisos CASCADE;
DROP TABLE IF EXISTS public.roles CASCADE;
DROP TABLE IF EXISTS public.companies CASCADE;

-- 2. Eliminar funciones
DROP FUNCTION IF EXISTS public.update_users_updated_at() CASCADE;
DROP FUNCTION IF EXISTS public.update_stock_on_sale() CASCADE;
DROP FUNCTION IF EXISTS public.log_audit_changes() CASCADE;

-- ✅ Base de datos completamente limpia - LISTO PARA NUEVO SCHEMA
