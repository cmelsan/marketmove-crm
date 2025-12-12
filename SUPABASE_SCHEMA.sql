-- ============================================================
-- ESQUEMA COMPLETO DE BASE DE DATOS - SUPABASE
-- MarketMove CRM App
-- ============================================================

-- ============================================================
-- 1. EMPRESAS (PRIMERO - sin dependencias)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.companies (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nombre VARCHAR(255) NOT NULL,
  ruc VARCHAR(20) UNIQUE,
  telefono VARCHAR(20),
  email VARCHAR(100),
  direccion TEXT,
  ciudad VARCHAR(100),
  pais VARCHAR(100),
  logo_url TEXT,
  owner_id UUID,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_companies_is_active ON public.companies(is_active);

ALTER TABLE public.companies ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 2. USUARIOS Y AUTENTICACIÓN
-- ============================================================

CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  phone_number TEXT,
  avatar_url TEXT,
  role TEXT DEFAULT 'empleado' CHECK (role IN ('superadmin', 'owner', 'empleado')),
  company_id UUID REFERENCES public.companies(id),
  permissions JSONB DEFAULT '[]'::jsonb,
  is_active BOOLEAN DEFAULT true,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_company_id ON public.users(company_id);
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON public.users(is_active);

-- NOTA: RLS DESHABILITADO EN USERS para evitar recursión infinita
-- La validación de acceso se hará en el cliente/API
-- ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION public.update_users_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trigger_users_updated_at
  BEFORE UPDATE ON public.users
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

-- ============================================================
-- 2b. ACTUALIZAR FOREIGN KEY DE COMPANIES DESPUÉS DE CREAR USERS
-- ============================================================

-- Eliminar constraint si existe (para evitar errores de duplicado)
DO $$ 
BEGIN 
  IF EXISTS (SELECT 1 FROM information_schema.table_constraints 
             WHERE constraint_name = 'fk_companies_owner_id') THEN
    ALTER TABLE public.companies DROP CONSTRAINT fk_companies_owner_id;
  END IF;
END $$;

-- Agregar constraint de nuevo
ALTER TABLE public.companies 
  ADD CONSTRAINT fk_companies_owner_id 
  FOREIGN KEY (owner_id) REFERENCES public.users(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_companies_owner_id ON public.companies(owner_id);

CREATE OR REPLACE TRIGGER trigger_companies_updated_at
  BEFORE UPDATE ON public.companies
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

-- ============================================================
-- 3. ROLES Y PERMISOS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.roles (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(50) UNIQUE NOT NULL,
  descripcion TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insertar roles (estructura 3-tier)
INSERT INTO public.roles (nombre, descripcion) VALUES
  ('superadmin', 'Administrador supremo - acceso total del sistema'),
  ('owner', 'Dueño de empresa - gestiona su empresa'),
  ('empleado', 'Empleado - crea ventas y gastos')
ON CONFLICT (nombre) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.permisos (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(100) UNIQUE NOT NULL,
  descripcion TEXT,
  categoria VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insertar permisos
INSERT INTO public.permisos (nombre, descripcion, categoria) VALUES
  ('users.create', 'Crear usuarios', 'users'),
  ('users.read', 'Ver usuarios', 'users'),
  ('users.update', 'Editar usuarios', 'users'),
  ('users.delete', 'Eliminar usuarios', 'users'),
  ('products.create', 'Crear productos', 'products'),
  ('products.read', 'Ver productos', 'products'),
  ('products.update', 'Editar productos', 'products'),
  ('products.delete', 'Eliminar productos', 'products'),
  ('sales.create', 'Crear ventas', 'sales'),
  ('sales.read', 'Ver ventas', 'sales'),
  ('sales.update', 'Editar ventas', 'sales'),
  ('sales.delete', 'Eliminar ventas', 'sales'),
  ('expenses.create', 'Crear gastos', 'expenses'),
  ('expenses.read', 'Ver gastos', 'expenses'),
  ('expenses.update', 'Editar gastos', 'expenses'),
  ('expenses.delete', 'Eliminar gastos', 'expenses'),
  ('reports.view', 'Ver reportes', 'reports'),
  ('reports.export', 'Exportar reportes', 'reports')
ON CONFLICT (nombre) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.role_permisos (
  id SERIAL PRIMARY KEY,
  role_id INT REFERENCES public.roles(id) ON DELETE CASCADE,
  permiso_id INT REFERENCES public.permisos(id) ON DELETE CASCADE,
  UNIQUE(role_id, permiso_id)
);

-- Asignar permisos a roles
-- SuperAdmin: todos los permisos
INSERT INTO public.role_permisos (role_id, permiso_id)
SELECT r.id, p.id FROM public.roles r, public.permisos p
WHERE r.nombre = 'superadmin'
ON CONFLICT DO NOTHING;

-- Owner: todos excepto users.delete
INSERT INTO public.role_permisos (role_id, permiso_id)
SELECT r.id, p.id FROM public.roles r, public.permisos p
WHERE r.nombre = 'owner' AND p.nombre != 'users.delete'
ON CONFLICT DO NOTHING;

-- Empleado: sales, expenses, products (create/read)
INSERT INTO public.role_permisos (role_id, permiso_id)
SELECT r.id, p.id FROM public.roles r, public.permisos p
WHERE r.nombre = 'empleado' AND p.nombre ~ '^(sales|expenses|products)\.(create|read)$'
ON CONFLICT DO NOTHING;

-- ============================================================
-- 4. PRODUCTOS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  nombre VARCHAR(255) NOT NULL,
  descripcion TEXT,
  sku VARCHAR(100) UNIQUE NOT NULL,
  precio DECIMAL(12, 2) NOT NULL CHECK (precio > 0),
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
  categoria VARCHAR(100) NOT NULL,
  imagen_url TEXT,
  activo BOOLEAN DEFAULT true,
  created_by UUID REFERENCES public.users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_products_company_id ON public.products(company_id);
CREATE INDEX IF NOT EXISTS idx_products_sku ON public.products(sku);
CREATE INDEX IF NOT EXISTS idx_products_categoria ON public.products(categoria);
CREATE INDEX IF NOT EXISTS idx_products_activo ON public.products(activo);

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE TRIGGER trigger_products_updated_at
  BEFORE UPDATE ON public.products
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

-- ============================================================
-- 5. CLIENTES
-- ============================================================

CREATE TABLE IF NOT EXISTS public.customers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  nombre VARCHAR(255) NOT NULL,
  email VARCHAR(100),
  telefono VARCHAR(20),
  ciudad VARCHAR(100),
  direccion TEXT,
  es_frecuente BOOLEAN DEFAULT false,
  total_compras DECIMAL(12, 2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_customers_company_id ON public.customers(company_id);
CREATE INDEX IF NOT EXISTS idx_customers_email ON public.customers(email);

ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE TRIGGER trigger_customers_updated_at
  BEFORE UPDATE ON public.customers
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

-- ============================================================
-- 6. VENTAS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.sales (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE RESTRICT,
  cantidad INT NOT NULL CHECK (cantidad > 0),
  precio_unitario DECIMAL(12, 2) NOT NULL CHECK (precio_unitario > 0),
  monto DECIMAL(12, 2) NOT NULL CHECK (monto > 0),
  metodo_pago VARCHAR(50) NOT NULL CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'transferencia', 'cheque')),
  cliente_id UUID REFERENCES public.customers(id),
  descripcion TEXT,
  estado VARCHAR(20) DEFAULT 'completada' CHECK (estado IN ('pendiente', 'completada', 'cancelada')),
  notas TEXT,
  fecha DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_sales_company_id ON public.sales(company_id);
CREATE INDEX IF NOT EXISTS idx_sales_user_id ON public.sales(user_id);
CREATE INDEX IF NOT EXISTS idx_sales_product_id ON public.sales(product_id);
CREATE INDEX IF NOT EXISTS idx_sales_fecha ON public.sales(fecha);
CREATE INDEX IF NOT EXISTS idx_sales_metodo_pago ON public.sales(metodo_pago);
CREATE INDEX IF NOT EXISTS idx_sales_estado ON public.sales(estado);

ALTER TABLE public.sales ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE TRIGGER trigger_sales_updated_at
  BEFORE UPDATE ON public.sales
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

CREATE OR REPLACE FUNCTION public.update_stock_on_sale()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.products 
  SET stock = stock - NEW.cantidad
  WHERE id = NEW.product_id AND stock >= NEW.cantidad;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trigger_update_stock_on_sale
  AFTER INSERT ON public.sales
  FOR EACH ROW
  EXECUTE FUNCTION public.update_stock_on_sale();

-- ============================================================
-- 7. GASTOS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.expenses (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
  cantidad INT,
  categoria VARCHAR(100) NOT NULL,
  monto DECIMAL(12, 2) NOT NULL CHECK (monto > 0),
  metodo_pago VARCHAR(50) NOT NULL CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'transferencia', 'cheque')),
  descripcion TEXT NOT NULL,
  comprobante_url TEXT,
  estado VARCHAR(20) DEFAULT 'aprobado' CHECK (estado IN ('pendiente', 'aprobado', 'rechazado')),
  fecha DATE NOT NULL,
  notas TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_expenses_company_id ON public.expenses(company_id);
CREATE INDEX IF NOT EXISTS idx_expenses_user_id ON public.expenses(user_id);
CREATE INDEX IF NOT EXISTS idx_expenses_fecha ON public.expenses(fecha);
CREATE INDEX IF NOT EXISTS idx_expenses_categoria ON public.expenses(categoria);
CREATE INDEX IF NOT EXISTS idx_expenses_estado ON public.expenses(estado);

ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE TRIGGER trigger_expenses_updated_at
  BEFORE UPDATE ON public.expenses
  FOR EACH ROW
  EXECUTE FUNCTION public.update_users_updated_at();

-- ============================================================
-- 8. AUDITORÍA
-- ============================================================

CREATE TABLE IF NOT EXISTS public.audit_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company_id UUID REFERENCES public.companies(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  accion VARCHAR(50) NOT NULL,
  tabla VARCHAR(100) NOT NULL,
  registro_id VARCHAR(100),
  cambios_antiguos JSONB,
  cambios_nuevos JSONB,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_audit_company_id ON public.audit_logs(company_id);
CREATE INDEX IF NOT EXISTS idx_audit_user_id ON public.audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_tabla ON public.audit_logs(tabla);
CREATE INDEX IF NOT EXISTS idx_audit_created_at ON public.audit_logs(created_at);

CREATE OR REPLACE FUNCTION public.log_audit_changes()
RETURNS TRIGGER AS $$
DECLARE
  v_company_id UUID;
BEGIN
  IF TG_TABLE_NAME = 'users' THEN
    v_company_id := NEW.company_id;
  ELSIF TG_TABLE_NAME = 'products' THEN
    v_company_id := NEW.company_id;
  ELSIF TG_TABLE_NAME = 'sales' THEN
    v_company_id := NEW.company_id;
  ELSIF TG_TABLE_NAME = 'expenses' THEN
    v_company_id := NEW.company_id;
  END IF;

  INSERT INTO public.audit_logs (
    company_id, user_id, accion, tabla, registro_id,
    cambios_antiguos, cambios_nuevos
  ) VALUES (
    v_company_id,
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    COALESCE(NEW.id::TEXT, OLD.id::TEXT),
    CASE WHEN TG_OP = 'UPDATE' THEN row_to_json(OLD) ELSE NULL END,
    CASE WHEN TG_OP = 'DELETE' THEN row_to_json(OLD) ELSE row_to_json(NEW) END
  );

  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trigger_audit_users
  AFTER INSERT OR UPDATE OR DELETE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

-- DESACTIVADO TEMPORALMENTE PARA EVITAR ERRORES CON SUPERADMIN
-- ALTER TABLE public.users DISABLE TRIGGER trigger_audit_users;

CREATE OR REPLACE TRIGGER trigger_audit_products
  AFTER INSERT OR UPDATE OR DELETE ON public.products
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

CREATE OR REPLACE TRIGGER trigger_audit_sales
  AFTER INSERT OR UPDATE OR DELETE ON public.sales
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

CREATE OR REPLACE TRIGGER trigger_audit_expenses
  AFTER INSERT OR UPDATE OR DELETE ON public.expenses
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

-- ============================================================
-- 9. ROW LEVEL SECURITY (RLS)
-- ============================================================

-- Eliminar políticas antiguas si existen
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "authenticated_users_read_own" ON public.users;
  DROP POLICY IF EXISTS "authenticated_users_update_own" ON public.users;
  DROP POLICY IF EXISTS "superadmin_users_all" ON public.users;
  DROP POLICY IF EXISTS "owner_users_own_company" ON public.users;
  DROP POLICY IF EXISTS "empleado_users_own_profile" ON public.users;
  DROP POLICY IF EXISTS "owner_companies_own" ON public.companies;
  DROP POLICY IF EXISTS "superadmin_companies_all" ON public.companies;
  DROP POLICY IF EXISTS "users_products_own_company" ON public.products;
  DROP POLICY IF EXISTS "users_create_products_own_company" ON public.products;
  DROP POLICY IF EXISTS "owner_update_products" ON public.products;
  DROP POLICY IF EXISTS "users_sales_own_company" ON public.sales;
  DROP POLICY IF EXISTS "users_create_sales" ON public.sales;
  DROP POLICY IF EXISTS "users_expenses_own_company" ON public.expenses;
  DROP POLICY IF EXISTS "users_create_expenses" ON public.expenses;
  DROP POLICY IF EXISTS "users_customers_own_company" ON public.customers;
  DROP POLICY IF EXISTS "users_audit_logs_own_company" ON public.audit_logs;
END $$;

-- USUARIOS - RLS DESHABILITADO (ver nota arriba)
-- Permitir que cualquier usuario autenticado lea su propio perfil
-- CREATE POLICY "authenticated_users_read_own" ON public.users
--   AS PERMISSIVE FOR SELECT
--   USING (id = auth.uid());

-- CREATE POLICY "authenticated_users_update_own" ON public.users
--   AS PERMISSIVE FOR UPDATE
--   USING (id = auth.uid());

-- Permitir superadmin leer/modificar todos los usuarios
-- CREATE POLICY "superadmin_users_all" ON public.users
--   AS PERMISSIVE FOR ALL
--   USING ((auth.uid() IN (SELECT id FROM public.users WHERE role = 'superadmin')));

-- Permitir owner leer/modificar usuarios de su empresa
-- CREATE POLICY "owner_users_own_company" ON public.users
--   AS PERMISSIVE FOR ALL
--   USING (
--     company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
--     AND (auth.uid() IN (SELECT id FROM public.users WHERE role = 'owner'))
--   );

-- CREATE POLICY "empleado_users_own_profile" ON public.users
--   AS PERMISSIVE FOR SELECT
--   USING (id = auth.uid());

-- EMPRESAS
CREATE POLICY "owner_companies_own" ON public.companies
  AS PERMISSIVE FOR ALL
  USING (
    owner_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'owner'
  );

CREATE POLICY "superadmin_companies_all" ON public.companies
  AS PERMISSIVE FOR ALL
  USING ((SELECT role FROM public.users WHERE id = auth.uid()) = 'superadmin');

-- PRODUCTOS
CREATE POLICY "users_products_own_company" ON public.products
  AS PERMISSIVE FOR SELECT
  USING (company_id = (SELECT company_id FROM public.users WHERE id = auth.uid()));

CREATE POLICY "users_create_products_own_company" ON public.products
  AS PERMISSIVE FOR INSERT
  WITH CHECK (
    company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
    AND auth.uid() IN (SELECT id FROM public.users WHERE role = 'owner')
  );

CREATE POLICY "owner_update_products" ON public.products
  AS PERMISSIVE FOR UPDATE
  USING (
    company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'owner'
  );

-- VENTAS
CREATE POLICY "users_sales_own_company" ON public.sales
  AS PERMISSIVE FOR SELECT
  USING (company_id = (SELECT company_id FROM public.users WHERE id = auth.uid()));

CREATE POLICY "users_create_sales" ON public.sales
  AS PERMISSIVE FOR INSERT
  WITH CHECK (
    company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
    AND user_id = auth.uid()
  );

-- GASTOS
CREATE POLICY "users_expenses_own_company" ON public.expenses
  AS PERMISSIVE FOR SELECT
  USING (company_id = (SELECT company_id FROM public.users WHERE id = auth.uid()));

CREATE POLICY "users_create_expenses" ON public.expenses
  AS PERMISSIVE FOR INSERT
  WITH CHECK (
    company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
    AND user_id = auth.uid()
  );

-- CLIENTES
CREATE POLICY "users_customers_own_company" ON public.customers
  AS PERMISSIVE FOR SELECT
  USING (company_id = (SELECT company_id FROM public.users WHERE id = auth.uid()));

-- AUDITORÍA
CREATE POLICY "users_audit_logs_own_company" ON public.audit_logs
  AS PERMISSIVE FOR SELECT
  USING (
    company_id = (SELECT company_id FROM public.users WHERE id = auth.uid())
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('superadmin', 'owner')
  );

-- ============================================================
-- 10. FUNCIONES RPC PARA EL APP
-- ============================================================

-- Función para obtener permisos de un rol
CREATE OR REPLACE FUNCTION public.get_permisos_por_rol(p_role TEXT)
RETURNS TABLE(id INT, nombre VARCHAR, descripcion TEXT, categoria VARCHAR) AS $$
BEGIN
  RETURN QUERY
  SELECT p.id, p.nombre, p.descripcion, p.categoria
  FROM public.permisos p
  INNER JOIN public.role_permisos rp ON p.id = rp.permiso_id
  INNER JOIN public.roles r ON rp.role_id = r.id
  WHERE r.nombre = p_role;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- ✅ SCHEMA COMPLETADO
-- ============================================================
