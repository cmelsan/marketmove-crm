-- ================================================================================
-- ROW LEVEL SECURITY (RLS) PARA MARKETMOVE CRM
-- ================================================================================
-- Ejecuta este script en Supabase SQL Editor
-- Esto habilita RLS sin romper el login
-- ================================================================================

-- ================================================================================
-- 1. TABLA: users (Autenticación y Perfiles)
-- ================================================================================
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Política: Cada usuario puede ver su propio perfil
CREATE POLICY "users_select_own" ON public.users
  FOR SELECT
  USING (auth.uid() = id);

-- Política: Superadmin puede ver todos los usuarios
CREATE POLICY "users_select_superadmin" ON public.users
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Owner puede ver usuarios de su empresa
CREATE POLICY "users_select_owner" ON public.users
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) = 'owner'
  );

-- Política: Cada usuario puede actualizar su propio perfil
CREATE POLICY "users_update_own" ON public.users
  FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Política: Superadmin puede actualizar cualquier usuario
CREATE POLICY "users_update_superadmin" ON public.users
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- ================================================================================
-- 2. TABLA: companies (Empresas)
-- ================================================================================
ALTER TABLE public.companies ENABLE ROW LEVEL SECURITY;

-- Política: Cada owner/usuario puede ver su empresa
CREATE POLICY "companies_select_own" ON public.companies
  FOR SELECT
  USING (
    id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Superadmin ve todas las empresas
CREATE POLICY "companies_select_superadmin" ON public.companies
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Owner puede actualizar su empresa
CREATE POLICY "companies_update_owner" ON public.companies
  FOR UPDATE
  USING (
    owner_id = auth.uid()
  );

-- Política: Superadmin puede actualizar cualquier empresa
CREATE POLICY "companies_update_superadmin" ON public.companies
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- ================================================================================
-- 3. TABLA: customers (Clientes)
-- ================================================================================
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

-- Política: Usuarios de la misma empresa pueden leer clientes
CREATE POLICY "customers_select_company" ON public.customers
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Superadmin ve todos los clientes
CREATE POLICY "customers_select_superadmin" ON public.customers
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Owner y superadmin pueden crear clientes
CREATE POLICY "customers_insert_admin" ON public.customers
  FOR INSERT
  WITH CHECK (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- Política: Owner y superadmin pueden actualizar clientes
CREATE POLICY "customers_update_admin" ON public.customers
  FOR UPDATE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- Política: Owner y superadmin pueden eliminar clientes
CREATE POLICY "customers_delete_admin" ON public.customers
  FOR DELETE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- ================================================================================
-- 4. TABLA: products (Productos)
-- ================================================================================
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

-- Política: Usuarios de la misma empresa pueden leer productos
CREATE POLICY "products_select_company" ON public.products
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Superadmin ve todos los productos
CREATE POLICY "products_select_superadmin" ON public.products
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Owner y superadmin pueden crear productos
CREATE POLICY "products_insert_admin" ON public.products
  FOR INSERT
  WITH CHECK (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- Política: Owner y superadmin pueden actualizar productos
CREATE POLICY "products_update_admin" ON public.products
  FOR UPDATE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- Política: Owner y superadmin pueden eliminar productos
CREATE POLICY "products_delete_admin" ON public.products
  FOR DELETE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (
      SELECT role FROM public.users WHERE id = auth.uid()
    ) IN ('owner', 'superadmin')
  );

-- ================================================================================
-- 5. TABLA: sales (Ventas)
-- ================================================================================
ALTER TABLE public.sales ENABLE ROW LEVEL SECURITY;

-- Política: Empleado ve solo sus propias ventas
CREATE POLICY "sales_select_own_employee" ON public.sales
  FOR SELECT
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner ve ventas de su empresa
CREATE POLICY "sales_select_company_owner" ON public.sales
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'owner'
  );

-- Política: Superadmin ve todas las ventas
CREATE POLICY "sales_select_superadmin" ON public.sales
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Solo pueden crear ventas en su empresa y asignarse a sí mismo
CREATE POLICY "sales_insert_employee" ON public.sales
  FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Owner puede crear ventas en su empresa
CREATE POLICY "sales_insert_owner" ON public.sales
  FOR INSERT
  WITH CHECK (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- Política: Empleado solo puede editar sus propias ventas
CREATE POLICY "sales_update_own_employee" ON public.sales
  FOR UPDATE
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner puede editar ventas de su empresa
CREATE POLICY "sales_update_owner" ON public.sales
  FOR UPDATE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- Política: Empleado solo puede eliminar sus propias ventas
CREATE POLICY "sales_delete_own_employee" ON public.sales
  FOR DELETE
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner puede eliminar ventas de su empresa
CREATE POLICY "sales_delete_owner" ON public.sales
  FOR DELETE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- ================================================================================
-- 6. TABLA: expenses (Gastos)
-- ================================================================================
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;

-- Política: Empleado ve solo sus propios gastos
CREATE POLICY "expenses_select_own_employee" ON public.expenses
  FOR SELECT
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner ve gastos de su empresa
CREATE POLICY "expenses_select_company_owner" ON public.expenses
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'owner'
  );

-- Política: Superadmin ve todos los gastos
CREATE POLICY "expenses_select_superadmin" ON public.expenses
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- Política: Solo pueden crear gastos en su empresa y asignarse a sí mismo
CREATE POLICY "expenses_insert_employee" ON public.expenses
  FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Owner puede crear gastos en su empresa
CREATE POLICY "expenses_insert_owner" ON public.expenses
  FOR INSERT
  WITH CHECK (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- Política: Empleado solo puede editar sus propios gastos
CREATE POLICY "expenses_update_own_employee" ON public.expenses
  FOR UPDATE
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner puede editar gastos de su empresa
CREATE POLICY "expenses_update_owner" ON public.expenses
  FOR UPDATE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- Política: Empleado solo puede eliminar sus propios gastos
CREATE POLICY "expenses_delete_own_employee" ON public.expenses
  FOR DELETE
  USING (
    user_id = auth.uid()
    AND (SELECT role FROM public.users WHERE id = auth.uid()) = 'empleado'
  );

-- Política: Owner puede eliminar gastos de su empresa
CREATE POLICY "expenses_delete_owner" ON public.expenses
  FOR DELETE
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
    AND (SELECT role FROM public.users WHERE id = auth.uid()) IN ('owner', 'superadmin')
  );

-- ================================================================================
-- 7. TABLA: audit_logs (Registro de auditoría)
-- ================================================================================
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Política: Solo pueden leer logs de su empresa
CREATE POLICY "audit_logs_select_company" ON public.audit_logs
  FOR SELECT
  USING (
    company_id = (
      SELECT company_id FROM public.users
      WHERE id = auth.uid()
    )
  );

-- Política: Superadmin ve todos los logs
CREATE POLICY "audit_logs_select_superadmin" ON public.audit_logs
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'superadmin'
    )
  );

-- ================================================================================
-- 8. TABLA: roles (Solo lectura para consultas)
-- ================================================================================
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer roles (necesario para validaciones)
CREATE POLICY "roles_select_all" ON public.roles
  FOR SELECT
  USING (true);

-- ================================================================================
-- 9. TABLA: permisos (Solo lectura para consultas)
-- ================================================================================
ALTER TABLE public.permisos ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer permisos (necesario para validaciones)
CREATE POLICY "permisos_select_all" ON public.permisos
  FOR SELECT
  USING (true);

-- ================================================================================
-- 10. TABLA: role_permisos (Solo lectura para consultas)
-- ================================================================================
ALTER TABLE public.role_permisos ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer relación rol-permisos (necesario para validaciones)
CREATE POLICY "role_permisos_select_all" ON public.role_permisos
  FOR SELECT
  USING (true);

-- ================================================================================
-- VERIFICACIÓN: Ejecuta esto para confirmar que todo está habilitado
-- ================================================================================
-- SELECT tablename, rowsecurity FROM pg_tables 
-- WHERE schemaname = 'public' 
-- ORDER BY tablename;
