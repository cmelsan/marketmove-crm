-- ============================================================
-- CREAR USUARIOS CON ROLES Y EMPRESAS
-- Ejecuta esto DESPUÉS de crear los 10 usuarios en Auth
-- ============================================================

-- PASO 1: Desactivar triggers de auditoría
ALTER TABLE public.users DISABLE TRIGGER trigger_audit_users;
ALTER TABLE public.companies DISABLE TRIGGER trigger_companies_updated_at;

-- PASO 2: Limpiar datos anteriores
DELETE FROM public.audit_logs;
DELETE FROM public.users;
DELETE FROM public.companies;

-- PASO 3: CREAR SUPERADMIN
INSERT INTO public.users (
  id,
  email,
  full_name,
  phone_number,
  role,
  is_active,
  created_at
) 
SELECT 
  id,
  email,
  'Admin Sistema',
  '+51987654321',
  'superadmin',
  true,
  NOW()
FROM auth.users 
WHERE email = 'admin@marketmove.com'
ON CONFLICT (email) DO NOTHING;

-- PASO 4: CREAR EMPRESAS
INSERT INTO public.companies (nombre, ruc, telefono, email, direccion, ciudad, pais, is_active, created_at)
VALUES 
  ('TechStore SRL', '20123456789', '+51987654321', 'contacto@techstore.com', 'Av. Principal 123, Lima', 'Lima', 'Perú', true, NOW()),
  ('ModaHouse SRL', '20987654321', '+51987654322', 'contacto@modahouse.com', 'Jr. Secundaria 456, Lima', 'Lima', 'Perú', true, NOW()),
  ('FoodCourt SRL', '20111222333', '+51987654323', 'contacto@foodcourt.com', 'Av. Terciaria 789, Lima', 'Lima', 'Perú', true, NOW())
ON CONFLICT DO NOTHING;

-- PASO 5: CREAR DUEÑOS (OWNERS) Y ASIGNARLOS A EMPRESAS
INSERT INTO public.users (id, email, full_name, phone_number, role, company_id, is_active, created_at)
SELECT 
  au.id,
  au.email,
  CASE au.email
    WHEN 'dueño1@empresa1.com' THEN 'Juan Dueño - Empresa 1'
    WHEN 'dueño2@empresa2.com' THEN 'Carlos Dueño - Empresa 2'
    WHEN 'dueño3@empresa3.com' THEN 'María Dueño - Empresa 3'
  END,
  '+51987654321',
  'owner',
  (SELECT id FROM public.companies WHERE nombre = 
    CASE au.email
      WHEN 'dueño1@empresa1.com' THEN 'TechStore SRL'
      WHEN 'dueño2@empresa2.com' THEN 'ModaHouse SRL'
      WHEN 'dueño3@empresa3.com' THEN 'FoodCourt SRL'
    END
  ),
  true,
  NOW()
FROM auth.users au
WHERE au.email IN ('dueño1@empresa1.com', 'dueño2@empresa2.com', 'dueño3@empresa3.com')
ON CONFLICT (email) DO NOTHING;

-- PASO 6: ACTUALIZAR EMPRESAS CON SUS OWNERS
UPDATE public.companies c
SET owner_id = (SELECT id FROM public.users WHERE email = 'dueño1@empresa1.com' AND role = 'owner')
WHERE nombre = 'TechStore SRL';

UPDATE public.companies c
SET owner_id = (SELECT id FROM public.users WHERE email = 'dueño2@empresa2.com' AND role = 'owner')
WHERE nombre = 'ModaHouse SRL';

UPDATE public.companies c
SET owner_id = (SELECT id FROM public.users WHERE email = 'dueño3@empresa3.com' AND role = 'owner')
WHERE nombre = 'FoodCourt SRL';

-- PASO 7: CREAR EMPLEADOS (VENDEDORES)
INSERT INTO public.users (id, email, full_name, phone_number, role, company_id, is_active, created_at)
SELECT 
  au.id,
  au.email,
  CASE au.email
    WHEN 'vendedor1@empresa1.com' THEN 'Vendedor 1 - TechStore'
    WHEN 'vendedor2@empresa1.com' THEN 'Vendedor 2 - TechStore'
    WHEN 'vendedor1@empresa2.com' THEN 'Vendedor 1 - ModaHouse'
    WHEN 'vendedor2@empresa2.com' THEN 'Vendedor 2 - ModaHouse'
    WHEN 'vendedor1@empresa3.com' THEN 'Vendedor 1 - FoodCourt'
    WHEN 'vendedor2@empresa3.com' THEN 'Vendedor 2 - FoodCourt'
  END,
  '+51987654321',
  'empleado',
  (SELECT id FROM public.companies WHERE nombre = 
    CASE au.email
      WHEN 'vendedor1@empresa1.com' THEN 'TechStore SRL'
      WHEN 'vendedor2@empresa1.com' THEN 'TechStore SRL'
      WHEN 'vendedor1@empresa2.com' THEN 'ModaHouse SRL'
      WHEN 'vendedor2@empresa2.com' THEN 'ModaHouse SRL'
      WHEN 'vendedor1@empresa3.com' THEN 'FoodCourt SRL'
      WHEN 'vendedor2@empresa3.com' THEN 'FoodCourt SRL'
    END
  ),
  true,
  NOW()
FROM auth.users au
WHERE au.email IN (
  'vendedor1@empresa1.com', 'vendedor2@empresa1.com',
  'vendedor1@empresa2.com', 'vendedor2@empresa2.com',
  'vendedor1@empresa3.com', 'vendedor2@empresa3.com'
)
ON CONFLICT (email) DO NOTHING;

-- PASO 8: REACTIVAR TRIGGERS
ALTER TABLE public.users ENABLE TRIGGER trigger_audit_users;
ALTER TABLE public.companies ENABLE TRIGGER trigger_companies_updated_at;

-- ============================================================
-- VERIFICACIÓN FINAL
-- ============================================================

SELECT 
  u.email,
  u.full_name,
  u.role,
  c.nombre as empresa,
  u.is_active
FROM public.users u
LEFT JOIN public.companies c ON u.company_id = c.id
ORDER BY u.role DESC, u.email;

-- Contar usuarios por rol
SELECT role, COUNT(*) as cantidad FROM public.users GROUP BY role ORDER BY role DESC;

-- Contar empresas
SELECT COUNT(*) as total_empresas FROM public.companies;
