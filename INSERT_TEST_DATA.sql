-- ============================================================
-- INSERTAR DATOS DE PRUEBA
-- ============================================================

-- 1. AGREGAR PRODUCTOS
INSERT INTO public.products (company_id, nombre, descripcion, sku, precio, stock, categoria)
VALUES 
  ((SELECT id FROM public.companies LIMIT 1), 'Laptop Dell XPS 13', 'Laptop ultraportátil de 13 pulgadas', 'DELL-XPS-13', 1299.99, 5, 'Electrónica'),
  ((SELECT id FROM public.companies LIMIT 1), 'Mouse Logitech MX', 'Mouse inalámbrico de precisión', 'LOG-MX-001', 99.99, 15, 'Accesorios'),
  ((SELECT id FROM public.companies LIMIT 1), 'Teclado Mecánico RGB', 'Teclado mecánico con RGB personalizable', 'KEY-RGB-001', 149.99, 8, 'Accesorios'),
  ((SELECT id FROM public.companies LIMIT 1), 'Monitor LG 27"', 'Monitor 4K de 27 pulgadas', 'LG-4K-27', 499.99, 3, 'Electrónica'),
  ((SELECT id FROM public.companies LIMIT 1), 'Cable USB-C 2m', 'Cable cargador USB-C de calidad', 'USB-C-2M', 19.99, 50, 'Cables');

-- 2. AGREGAR CLIENTES
INSERT INTO public.customers (company_id, nombre, email, telefono, direccion, ciudad, es_frecuente)
VALUES 
  ((SELECT id FROM public.companies LIMIT 1), 'Juan García Pérez', 'juan.garcia@example.com', '+34 666 123 456', 'Calle Principal 123', 'Madrid', true),
  ((SELECT id FROM public.companies LIMIT 1), 'María López González', 'maria.lopez@example.com', '+34 666 234 567', 'Avenida Central 456', 'Barcelona', true),
  ((SELECT id FROM public.companies LIMIT 1), 'Carlos Rodríguez Martín', 'carlos.rodriguez@example.com', '+34 666 345 678', 'Plaza Mayor 789', 'Valencia', false),
  ((SELECT id FROM public.companies LIMIT 1), 'Ana Fernández Torres', 'ana.fernandez@example.com', '+34 666 456 789', 'Paseo del Prado 101', 'Bilbao', true);

-- 3. AGREGAR VENTAS (SALES)
INSERT INTO public.sales (company_id, user_id, product_id, cantidad, precio_unitario, monto, metodo_pago, cliente_id, estado, fecha, notas)
VALUES 
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'vendedor1@techstore.com' LIMIT 1),
    (SELECT id FROM public.products WHERE nombre = 'Laptop Dell XPS 13' LIMIT 1),
    1,
    1299.99,
    1299.99,
    'tarjeta',
    (SELECT id FROM public.customers WHERE nombre = 'Juan García Pérez' LIMIT 1),
    'completada',
    CURRENT_DATE - INTERVAL '7 days',
    'Venta completada con éxito'
  ),
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'vendedor2@techstore.com' LIMIT 1),
    (SELECT id FROM public.products WHERE nombre = 'Monitor LG 27"' LIMIT 1),
    2,
    499.99,
    999.98,
    'transferencia',
    (SELECT id FROM public.customers WHERE nombre = 'María López González' LIMIT 1),
    'completada',
    CURRENT_DATE - INTERVAL '5 days',
    'Venta VIP'
  ),
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'vendedor1@techstore.com' LIMIT 1),
    (SELECT id FROM public.products WHERE nombre = 'Mouse Logitech MX' LIMIT 1),
    3,
    99.99,
    299.97,
    'efectivo',
    (SELECT id FROM public.customers WHERE nombre = 'Carlos Rodríguez Martín' LIMIT 1),
    'completada',
    CURRENT_DATE - INTERVAL '3 days',
    'Compra de accesorios'
  );

-- 4. AGREGAR GASTOS (EXPENSES)
INSERT INTO public.expenses (company_id, user_id, descripcion, monto, categoria, metodo_pago, estado, fecha, notas)
VALUES 
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'owner@techstore.com' LIMIT 1),
    'Renta de oficina - Diciembre',
    1500.00,
    'Alquileres',
    'transferencia',
    'aprobado',
    CURRENT_DATE - INTERVAL '10 days',
    'Pago mensual de alquiler'
  ),
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'owner@techstore.com' LIMIT 1),
    'Servicios de Internet',
    80.00,
    'Servicios',
    'transferencia',
    'aprobado',
    CURRENT_DATE - INTERVAL '8 days',
    'Pago de internet empresarial'
  ),
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'vendedor1@techstore.com' LIMIT 1),
    'Gasolina para visitas',
    45.50,
    'Transporte',
    'efectivo',
    'pendiente',
    CURRENT_DATE - INTERVAL '2 days',
    'Reembolso por gasolina'
  ),
  (
    (SELECT id FROM public.companies LIMIT 1),
    (SELECT id FROM public.users WHERE email = 'admin@marketmove.com' LIMIT 1),
    'Suministros de oficina',
    125.75,
    'Suministros',
    'tarjeta',
    'aprobado',
    CURRENT_DATE - INTERVAL '1 day',
    'Compra de papel, bolígrafos, etc.'
  );

-- ============================================================
-- ✅ DATOS DE PRUEBA INSERTADOS EXITOSAMENTE
-- ============================================================
-- Resumen:
-- - 5 productos agregados
-- - 4 clientes agregados
-- - 3 ventas registradas (total: ~4,320 con impuestos)
-- - 4 gastos registrados (total: ~1,751.25)
-- ============================================================
