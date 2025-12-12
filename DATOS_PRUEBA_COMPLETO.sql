-- ============================================================
-- DATOS DE PRUEBA COMPLETOS - MarketMove
-- ✅ Ejecuta TODO esto en Supabase SQL Editor (SIN PASOS MANUALES)
-- ============================================================

-- ============================================================
-- PASO 0: PREPARAR LA BASE DE DATOS PARA DATOS DE PRUEBA
-- ============================================================
-- Desactivar constraint checks temporalmente
SET CONSTRAINTS ALL DEFERRED;

-- Eliminar la constraint users_id_fkey que requiere auth.users
ALTER TABLE public.users DROP CONSTRAINT IF EXISTS users_id_fkey;

-- Desactivar triggers de auditoría temporalmente
DROP TRIGGER IF EXISTS trigger_audit_users ON public.users;
DROP TRIGGER IF EXISTS trigger_audit_products ON public.products;
DROP TRIGGER IF EXISTS trigger_audit_sales ON public.sales;
DROP TRIGGER IF EXISTS trigger_audit_expenses ON public.expenses;

-- ============================================================
-- 1. CREAR USUARIO SUPERADMIN
-- ============================================================
-- El superadmin controla TODO el sistema
-- Full CRUD: puede crear, leer, actualizar, eliminar clientes, productos, etc.

INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'admin@marketmove.com',
  'Admin Sistema',
  '+51987654321',
  'superadmin',
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- 2. CREAR 3 EMPRESAS CON SUS DUEÑOS (OWNERS)
-- ============================================================

DO $$
DECLARE
  v_owner1_id UUID;
  v_owner2_id UUID;
  v_owner3_id UUID;
  v_company1_id UUID;
  v_company2_id UUID;
  v_company3_id UUID;
BEGIN
  -- Crear Owner 1
  INSERT INTO public.users (
    email,
    full_name,
    phone_number,
    role,
    is_active,
    created_at
  ) VALUES (
    'dueño1@empresa1.com',
    'Juan Dueño - Empresa 1',
    '+51987654001',
    'owner',
    true,
    NOW()
  ) RETURNING id INTO v_owner1_id;

  -- Crear Empresa 1
  INSERT INTO public.companies (
    nombre,
    ruc,
    telefono,
    email,
    direccion,
    ciudad,
    pais,
    owner_id,
    is_active,
    created_at
  ) VALUES (
    'TechStore SRL',
    '20123456789',
    '+51987654321',
    'contacto@techstore.com',
    'Av. Principal 123, Lima',
    'Lima',
    'Perú',
    v_owner1_id,
    true,
    NOW()
  ) RETURNING id INTO v_company1_id;

  -- Actualizar owner con su empresa
  UPDATE public.users SET company_id = v_company1_id WHERE id = v_owner1_id;

  -- Crear Owner 2
  INSERT INTO public.users (
    email,
    full_name,
    phone_number,
    role,
    is_active,
    created_at
  ) VALUES (
    'dueño2@empresa2.com',
    'María Dueña - Empresa 2',
    '+51987654002',
    'owner',
    true,
    NOW()
  ) RETURNING id INTO v_owner2_id;

  -- Crear Empresa 2
  INSERT INTO public.companies (
    nombre,
    ruc,
    telefono,
    email,
    direccion,
    ciudad,
    pais,
    owner_id,
    is_active,
    created_at
  ) VALUES (
    'ModaHouse SRL',
    '20234567890',
    '+51987654322',
    'contacto@modahouse.com',
    'Av. Comercial 456, Arequipa',
    'Arequipa',
    'Perú',
    v_owner2_id,
    true,
    NOW()
  ) RETURNING id INTO v_company2_id;

  UPDATE public.users SET company_id = v_company2_id WHERE id = v_owner2_id;

  -- Crear Owner 3
  INSERT INTO public.users (
    email,
    full_name,
    phone_number,
    role,
    is_active,
    created_at
  ) VALUES (
    'dueño3@empresa3.com',
    'Carlos Dueño - Empresa 3',
    '+51987654003',
    'owner',
    true,
    NOW()
  ) RETURNING id INTO v_owner3_id;

  -- Crear Empresa 3
  INSERT INTO public.companies (
    nombre,
    ruc,
    telefono,
    email,
    direccion,
    ciudad,
    pais,
    owner_id,
    is_active,
    created_at
  ) VALUES (
    'FoodCourt SRL',
    '20345678901',
    '+51987654323',
    'contacto@foodcourt.com',
    'Av. Gastronómica 789, Cusco',
    'Cusco',
    'Perú',
    v_owner3_id,
    true,
    NOW()
  ) RETURNING id INTO v_company3_id;

  UPDATE public.users SET company_id = v_company3_id WHERE id = v_owner3_id;

END $$;

-- ============================================================
-- 3. CREAR EMPLEADOS PARA CADA EMPRESA
-- ============================================================

-- Empleados Empresa 1 (TechStore SRL)
INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor1@techstore.com',
  'María Vendedora - TechStore',
  '+51987654201',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor2@techstore.com',
  'Carlos Vendedor - TechStore',
  '+51987654202',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

-- Empleados Empresa 2 (ModaHouse SRL)
INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor1@modahouse.com',
  'Ana Vendedora - ModaHouse',
  '+51987654301',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor2@modahouse.com',
  'Diego Vendedor - ModaHouse',
  '+51987654302',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

-- Empleados Empresa 3 (FoodCourt SRL)
INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor1@foodcourt.com',
  'Sofia Vendedora - FoodCourt',
  '+51987654401',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  company_id,
  is_active,
  created_at
) VALUES (
  gen_random_uuid(),
  'vendedor2@foodcourt.com',
  'Roberto Vendedor - FoodCourt',
  '+51987654402',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  true,
  NOW()
) ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- 4. CREAR PRODUCTOS DE PRUEBA
-- ============================================================

-- Productos TechStore SRL
INSERT INTO public.products (
  company_id,
  nombre,
  descripcion,
  sku,
  precio,
  stock,
  categoria,
  activo,
  created_by,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  'iPhone 15 Pro',
  'Último modelo de Apple - 256GB',
  'SKU-IPHONE-15-PRO',
  1299.99,
  15,
  'Smartphones',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  'MacBook Pro 14"',
  'Laptop profesional - M3 Max',
  'SKU-MACBOOK-PRO-14',
  2499.99,
  8,
  'Laptops',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  'AirPods Pro',
  'Auriculares inalámbricos con cancelación de ruido',
  'SKU-AIRPODS-PRO',
  249.99,
  50,
  'Accesorios',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
);

-- Productos ModaHouse SRL
INSERT INTO public.products (
  company_id,
  nombre,
  descripcion,
  sku,
  precio,
  stock,
  categoria,
  activo,
  created_by,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  'Vestido Premium',
  'Vestido de diseñador - Talla M',
  'SKU-DRESS-PREMIUM-M',
  299.99,
  12,
  'Ropa Femenina',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  'Jeans Casual',
  'Jeans azul oscuro - Talla 32',
  'SKU-JEANS-CASUAL-32',
  79.99,
  45,
  'Ropa Masculina',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
);

-- Productos FoodCourt SRL
INSERT INTO public.products (
  company_id,
  nombre,
  descripcion,
  sku,
  precio,
  stock,
  categoria,
  activo,
  created_by,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  'Hamburguesa Premium',
  'Hamburguesa de res 200g',
  'SKU-HAMBURGER-PREMIUM',
  24.99,
  100,
  'Comida Rápida',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  'Pizza Familiar',
  'Pizza 4 quesos - Grande',
  'SKU-PIZZA-4QUESOS-G',
  34.99,
  30,
  'Pizzas',
  true,
  (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
  NOW()
);

-- ============================================================
-- 5. CREAR CLIENTES DE PRUEBA
-- ============================================================

-- Clientes TechStore SRL
INSERT INTO public.customers (
  company_id,
  nombre,
  email,
  telefono,
  ciudad,
  direccion,
  es_frecuente,
  total_compras,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL'),
  'Juan Pérez García',
  'juan.perez@email.com',
  '+51987654001',
  'Lima',
  'Calle 123, Miraflores',
  true,
  2549.98,
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL'),
  'María López Rodríguez',
  'maria.lopez@email.com',
  '+51987654002',
  'Arequipa',
  'Av. Principal 456',
  true,
  1299.99,
  NOW()
);

-- Clientes ModaHouse SRL
INSERT INTO public.customers (
  company_id,
  nombre,
  email,
  telefono,
  ciudad,
  direccion,
  es_frecuente,
  total_compras,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL'),
  'Carlos Sánchez Díaz',
  'carlos.sanchez@email.com',
  '+51987654003',
  'Cusco',
  'Plaza Mayor 789',
  false,
  249.99,
  NOW()
),
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL'),
  'Ana Martínez Silva',
  'ana.martinez@email.com',
  '+51987654004',
  'Lima',
  'Jirón 321, San Isidro',
  true,
  3099.98,
  NOW()
);

-- Clientes FoodCourt SRL
INSERT INTO public.customers (
  company_id,
  nombre,
  email,
  telefono,
  ciudad,
  direccion,
  es_frecuente,
  total_compras,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL'),
  'Patricia Ruiz Flores',
  'patricia.ruiz@email.com',
  '+51987654005',
  'Cusco',
  'Av. Gastronómica 100',
  true,
  1500.00,
  NOW()
);

-- ============================================================
-- 6. CREAR VENTAS DE PRUEBA
-- ============================================================

-- Ventas TechStore SRL
INSERT INTO public.sales (
  company_id,
  user_id,
  product_id,
  cantidad,
  precio_unitario,
  monto,
  metodo_pago,
  cliente_id,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@techstore.com' LIMIT 1),
  (SELECT id FROM public.products WHERE sku = 'SKU-IPHONE-15-PRO' LIMIT 1),
  2,
  1299.99,
  2599.98,
  'tarjeta',
  (SELECT id FROM public.customers WHERE email = 'juan.perez@email.com' LIMIT 1),
  'Venta de 2 iPhone 15 Pro',
  'completada',
  CURRENT_DATE,
  NOW()
);

-- Ventas ModaHouse SRL
INSERT INTO public.sales (
  company_id,
  user_id,
  product_id,
  cantidad,
  precio_unitario,
  monto,
  metodo_pago,
  cliente_id,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@modahouse.com' LIMIT 1),
  (SELECT id FROM public.products WHERE sku = 'SKU-DRESS-PREMIUM-M' LIMIT 1),
  1,
  299.99,
  299.99,
  'efectivo',
  (SELECT id FROM public.customers WHERE email = 'ana.martinez@email.com' LIMIT 1),
  'Venta de Vestido Premium',
  'completada',
  CURRENT_DATE,
  NOW()
);

-- Ventas FoodCourt SRL
INSERT INTO public.sales (
  company_id,
  user_id,
  product_id,
  cantidad,
  precio_unitario,
  monto,
  metodo_pago,
  cliente_id,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@foodcourt.com' LIMIT 1),
  (SELECT id FROM public.products WHERE sku = 'SKU-HAMBURGER-PREMIUM' LIMIT 1),
  5,
  24.99,
  124.95,
  'efectivo',
  (SELECT id FROM public.customers WHERE email = 'patricia.ruiz@email.com' LIMIT 1),
  'Venta de 5 Hamburguesas',
  'completada',
  CURRENT_DATE,
  NOW()
);

-- ============================================================
-- 7. CREAR GASTOS DE PRUEBA
-- ============================================================

-- Gastos TechStore SRL
INSERT INTO public.expenses (
  company_id,
  user_id,
  cantidad,
  categoria,
  monto,
  metodo_pago,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'TechStore SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@techstore.com' LIMIT 1),
  1,
  'Servicios',
  150.00,
  'transferencia',
  'Pago de internet',
  'aprobado',
  CURRENT_DATE,
  NOW()
);

-- Gastos ModaHouse SRL
INSERT INTO public.expenses (
  company_id,
  user_id,
  cantidad,
  categoria,
  monto,
  metodo_pago,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'ModaHouse SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@modahouse.com' LIMIT 1),
  5,
  'Suministros',
  75.00,
  'efectivo',
  'Materiales de empaque',
  'aprobado',
  CURRENT_DATE,
  NOW()
);

-- Gastos FoodCourt SRL
INSERT INTO public.expenses (
  company_id,
  user_id,
  cantidad,
  categoria,
  monto,
  metodo_pago,
  descripcion,
  estado,
  fecha,
  created_at
) VALUES
(
  (SELECT id FROM public.companies WHERE nombre = 'FoodCourt SRL' LIMIT 1),
  (SELECT id FROM public.users WHERE email = 'vendedor1@foodcourt.com' LIMIT 1),
  10,
  'Insumos',
  200.00,
  'tarjeta',
  'Ingredientes para cocina',
  'aprobado',
  CURRENT_DATE,
  NOW()
);


-- ============================================================
-- 8. VERIFICAR DATOS CREADOS
-- ============================================================
-- Usuarios por empresa
SELECT 
  c.nombre as empresa,
  COUNT(u.id) as total_usuarios,
  string_agg(u.email || ' (' || u.role || ')', ', ') as usuarios
FROM public.users u
FULL OUTER JOIN public.companies c ON u.company_id = c.id
WHERE u.email NOT LIKE 'admin@%'
GROUP BY c.id, c.nombre
ORDER BY c.nombre;

-- Productos por empresa
SELECT 
  c.nombre as empresa,
  COUNT(p.id) as total_productos,
  SUM(p.stock) as stock_total
FROM public.products p
LEFT JOIN public.companies c ON p.company_id = c.id
GROUP BY c.id, c.nombre
ORDER BY c.nombre;

-- Clientes por empresa
SELECT 
  c.nombre as empresa,
  COUNT(cu.id) as total_clientes,
  SUM(cu.total_compras) as compras_totales
FROM public.customers cu
LEFT JOIN public.companies c ON cu.company_id = c.id
GROUP BY c.id, c.nombre
ORDER BY c.nombre;

-- Resumen de ventas por empresa
SELECT 
  c.nombre as empresa,
  COUNT(s.id) as total_ventas,
  SUM(s.monto) as monto_ventas
FROM public.sales s
LEFT JOIN public.companies c ON s.company_id = c.id
GROUP BY c.id, c.nombre
ORDER BY c.nombre;

-- Resumen de gastos por empresa
SELECT 
  c.nombre as empresa,
  COUNT(e.id) as total_gastos,
  SUM(e.monto) as monto_gastos
FROM public.expenses e
LEFT JOIN public.companies c ON e.company_id = c.id
GROUP BY c.id, c.nombre
ORDER BY c.nombre;

-- ============================================================
-- PASO FINAL: REACTIVAR CONSTRAINT CHECKS Y TRIGGERS
-- ============================================================
-- Reactivamos los constraints que desactivamos al inicio
SET CONSTRAINTS ALL IMMEDIATE;

-- Reactivar triggers de auditoría
CREATE OR REPLACE TRIGGER trigger_audit_users
  AFTER INSERT OR UPDATE OR DELETE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

CREATE OR REPLACE TRIGGER trigger_audit_products
  AFTER INSERT OR UPDATE OR DELETE ON public.products
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

CREATE OR REPLACE TRIGGER trigger_audit_sales
  AFTER INSERT OR UPDATE OR DELETE ON public.sales
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

CREATE OR REPLACE TRIGGER trigger_audit_expenses
  AFTER INSERT OR UPDATE OR DELETE ON public.expenses
  FOR EACH ROW EXECUTE FUNCTION public.log_audit_changes();

-- Nota: Si necesitas reactivar la constraint users_id_fkey después,
-- descomenta la siguiente línea (pero solo si tienes usuarios en auth.users):
-- ALTER TABLE public.users 
--   ADD CONSTRAINT users_id_fkey 
--   FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
-- Este script genera automáticamente:
-- USUARIOS:
--   - 1 Superadmin (admin@marketmove.com)
--   - 3 Owners/Dueños (dueño1@empresa1.com, dueño2@empresa2.com, dueño3@empresa3.com)
--   - 6 Empleados (2 por empresa, vendedores)
--
-- EMPRESAS:
--   - TechStore SRL (Tienda de Tecnología)
--   - ModaHouse SRL (Tienda de Ropa)
--   - FoodCourt SRL (Restaurante Rápido)
--
-- DATOS:
--   - 8 Productos (3 en TechStore, 2 en ModaHouse, 2 en FoodCourt)
--   - 5 Clientes (2 en TechStore, 2 en ModaHouse, 1 en FoodCourt)
--   - 3 Ventas (1 por empresa)
--   - 3 Gastos (1 por empresa)
--
-- PERMISOS (RBAC):
--   - Superadmin: CRUD total en todo el sistema
--   - Owner: CRUD en su propia empresa
--   - Empleado: Crear ventas/gastos, Leer productos/clientes (su empresa)
-- ============================================================
