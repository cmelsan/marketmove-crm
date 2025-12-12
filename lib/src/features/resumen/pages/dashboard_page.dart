import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';
import '../../../shared/widgets/export_button.dart';
import '../../../shared/services/excel_export_service.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  // Estadísticas comunes
  double _ingresos = 0;
  double _gastos = 0;
  int _clientes = 0;
  int _productos = 0;
  
  // Estadísticas adicionales
  int _ventasCount = 0;
  int _gastosCount = 0;
  double _gananciaNeta = 0;
  double _gananciaDia = 0;
  double _ingresosDia = 0;
  double _gastosDia = 0;
  
  // Comparativa y alertas
  double _ingresosAnterior = 0;
  double _gastosAnterior = 0;
  List<Map<String, dynamic>> _productosStockBajo = [];
  
  bool _cargando = true;
  String? _userRole;
  String? _userName;
  late PermissionService _permissionService;

  @override
  void initState() {
    super.initState();
    _permissionService = PermissionService();
    _obtenerRolYCargar();
  }

  void _obtenerRolYCargar() async {
    try {
      final rol = await _permissionService.obtenerRolActual();
      final user = Supabase.instance.client.auth.currentUser;
      
      setState(() {
        _userRole = rol;
        _userName = user?.userMetadata?['full_name'] as String? ?? user?.email?.split('@').first ?? 'Usuario';
      });
      
      _cargarDatos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener rol: $e')),
        );
      }
    }
  }

  void _cargarDatos() async {
    try {
      setState(() => _cargando = true);
      
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      
      final now = DateTime.now();
      final hoy = DateTime(now.year, now.month, now.day);
      final ayer = hoy.subtract(const Duration(days: 1));
      final hace30dias = hoy.subtract(const Duration(days: 30));
      
      // SUPERADMIN: Carga TODO
      if (_userRole == 'superadmin') {
        // Datos del día
        final ventasDiaResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        final gastosDiaResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto')
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        // Datos globales
        final ventasResponse = await Supabase.instance.client
            .from('sales')
            .select('monto');
        final gastosResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto');
        final clientesResponse = await Supabase.instance.client
            .from('customers')
            .select('id');
        final productosResponse = await Supabase.instance.client
            .from('products')
            .select('id, stock, nombre');
        
        // Datos mes anterior
        final ventasAnteriorResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .gte('created_at', hace30dias.toIso8601String());
        
        double sumaIngresos = 0;
        double sumaGastos = 0;
        double sumaIngresosDia = 0;
        double sumaGastosDia = 0;
        double sumaIngresosAnterior = 0;

        for (var venta in ventasResponse) {
          sumaIngresos += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosResponse) {
          sumaGastos += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var venta in ventasDiaResponse) {
          sumaIngresosDia += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosDiaResponse) {
          sumaGastosDia += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var venta in ventasAnteriorResponse) {
          sumaIngresosAnterior += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        // Alertas de stock bajo
        List<Map<String, dynamic>> alertas = [];
        for (var producto in productosResponse) {
          int stock = (producto['stock'] as num?)?.toInt() ?? 0;
          if (stock < 10) {
            alertas.add(producto);
          }
        }

        setState(() {
          _ingresos = sumaIngresos;
          _gastos = sumaGastos;
          _gananciaNeta = sumaIngresos - sumaGastos;
          _ingresosDia = sumaIngresosDia;
          _gastosDia = sumaGastosDia;
          _gananciaDia = sumaIngresosDia - sumaGastosDia;
          _ingresosAnterior = sumaIngresosAnterior;
          _clientes = clientesResponse.length;
          _productos = productosResponse.length;
          _ventasCount = ventasResponse.length;
          _gastosCount = gastosResponse.length;
          _productosStockBajo = alertas;
          _cargando = false;
        });
      }
      // OWNER: Carga datos de su empresa
      else if (_userRole == 'owner') {
        final userCompany = await Supabase.instance.client
            .from('users')
            .select('company_id')
            .eq('id', user.id)
            .single();
        
        final companyId = userCompany['company_id'];
        
        // Datos del día
        final ventasDiaResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .eq('company_id', companyId)
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        final gastosDiaResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto')
            .eq('company_id', companyId)
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        // Datos globales
        final ventasResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .eq('company_id', companyId);
        final gastosResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto')
            .eq('company_id', companyId);
        final clientesResponse = await Supabase.instance.client
            .from('customers')
            .select('id')
            .eq('company_id', companyId);
        final productosResponse = await Supabase.instance.client
            .from('products')
            .select('id, stock, nombre')
            .eq('company_id', companyId);
        
        // Datos mes anterior
        final ventasAnteriorResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .eq('company_id', companyId)
            .gte('created_at', hace30dias.toIso8601String());
        
        double sumaIngresos = 0;
        double sumaGastos = 0;
        double sumaIngresosDia = 0;
        double sumaGastosDia = 0;
        double sumaIngresosAnterior = 0;

        for (var venta in ventasResponse) {
          sumaIngresos += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosResponse) {
          sumaGastos += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var venta in ventasDiaResponse) {
          sumaIngresosDia += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosDiaResponse) {
          sumaGastosDia += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var venta in ventasAnteriorResponse) {
          sumaIngresosAnterior += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        // Alertas de stock bajo
        List<Map<String, dynamic>> alertas = [];
        for (var producto in productosResponse) {
          int stock = (producto['stock'] as num?)?.toInt() ?? 0;
          if (stock < 10) {
            alertas.add(producto);
          }
        }

        setState(() {
          _ingresos = sumaIngresos;
          _gastos = sumaGastos;
          _gananciaNeta = sumaIngresos - sumaGastos;
          _ingresosDia = sumaIngresosDia;
          _gastosDia = sumaGastosDia;
          _gananciaDia = sumaIngresosDia - sumaGastosDia;
          _ingresosAnterior = sumaIngresosAnterior;
          _clientes = clientesResponse.length;
          _productos = productosResponse.length;
          _ventasCount = ventasResponse.length;
          _gastosCount = gastosResponse.length;
          _productosStockBajo = alertas;
          _cargando = false;
        });
      }
      // EMPLEADO: Carga solo SUS datos
      else if (_userRole == 'empleado') {
        // Datos del día
        final ventasDiaResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .eq('user_id', user.id)
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        final gastosDiaResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto')
            .eq('user_id', user.id)
            .gte('created_at', hoy.toIso8601String())
            .lt('created_at', hoy.add(const Duration(days: 1)).toIso8601String());
        
        // Datos globales
        final ventasResponse = await Supabase.instance.client
            .from('sales')
            .select('monto')
            .eq('user_id', user.id);
        final gastosResponse = await Supabase.instance.client
            .from('expenses')
            .select('monto')
            .eq('user_id', user.id);
        
        double sumaIngresos = 0;
        double sumaGastos = 0;
        double sumaIngresosDia = 0;
        double sumaGastosDia = 0;

        for (var venta in ventasResponse) {
          sumaIngresos += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosResponse) {
          sumaGastos += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var venta in ventasDiaResponse) {
          sumaIngresosDia += (venta['monto'] as num?)?.toDouble() ?? 0;
        }

        for (var gasto in gastosDiaResponse) {
          sumaGastosDia += (gasto['monto'] as num?)?.toDouble() ?? 0;
        }

        setState(() {
          _ingresos = sumaIngresos;
          _gastos = sumaGastos;
          _gananciaNeta = sumaIngresos - sumaGastos;
          _ingresosDia = sumaIngresosDia;
          _gastosDia = sumaGastosDia;
          _gananciaDia = sumaIngresosDia - sumaGastosDia;
          _clientes = 0; // Empleado no ve clientes agregados
          _productos = 0; // Empleado no ve productos agregados
          _ventasCount = ventasResponse.length;
          _gastosCount = gastosResponse.length;
          _productosStockBajo = [];
          _cargando = false;
        });
      }
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  
                  // Mostrar diferente contenido según el rol
                  if (_userRole == 'superadmin')
                    _buildSuperadminDashboard()
                  else if (_userRole == 'owner')
                    _buildOwnerDashboard()
                  else if (_userRole == 'empleado')
                    _buildEmpleadoDashboard(),
                  
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // ===== DASHBOARD SUPERADMIN (Datos Globales) =====
  Widget _buildSuperadminDashboard() {
    return Column(
      children: [
        _buildDayPerformance(),
        _buildStatsRow(),
        _buildFinancialSummary(),
        _buildMonthlyComparison(),
        if (_productosStockBajo.isNotEmpty) _buildLowStockAlerts(),
        _buildQuickAccessAdmin(),
      ],
    );
  }

  // ===== DASHBOARD OWNER (Datos de Empresa) =====
  Widget _buildOwnerDashboard() {
    return Column(
      children: [
        _buildDayPerformance(),
        _buildStatsRow(),
        _buildFinancialSummary(),
        _buildMonthlyComparison(),
        if (_productosStockBajo.isNotEmpty) _buildLowStockAlerts(),
        _buildQuickAccessAdmin(),
      ],
    );
  }

  // ===== DASHBOARD EMPLEADO (Datos Personales) =====
  Widget _buildEmpleadoDashboard() {
    return Column(
      children: [
        _buildDayPerformance(),
        
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatCard('Mis Ventas', _ventasCount.toString(), 
                  const Color(0xFF3B82F6), Icons.shopping_cart, 'text-blue-500'),
                const SizedBox(width: 12),
                _buildStatCard('Mis Gastos', _gastosCount.toString(), 
                  const Color(0xFFEF4444), Icons.money_off, 'text-red-500'),
                const SizedBox(width: 12),
                _buildStatCard('Ingresos', 'S/ ${_ingresos.toStringAsFixed(2)}', 
                  const Color(0xFF10B981), Icons.trending_up, 'text-teal-500'),
              ],
            ),
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mi Resumen Personal',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildFinancialItem('Total Ingresos', _ingresos, const Color(0xFF10B981)),
                    _buildFinancialItem('Total Gastos', _gastos, const Color(0xFFEF4444)),
                    _buildFinancialItem('Neto', _gananciaNeta, _gananciaNeta >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Acciones Disponibles',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.2,
                children: [
                  _buildQuickAccessCard('Mis Ventas', Icons.shopping_cart, const Color(0xFF3B82F6), () => context.go('/dashboard/ventas')),
                  _buildQuickAccessCard('Registrar Gasto', Icons.money_off, const Color(0xFFEF4444), () => context.go('/dashboard/gastos')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final colors = _getRoleColors();
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors['gradient'] as List<Color>,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenido, $_userName',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getRoleLabel(_userRole),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildRoleBadge(),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _exportarReporte,
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Reportes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _cargarDatos,
                      tooltip: 'Actualizar datos',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      border: Border.all(color: Colors.red.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: _handleLogout,
                      tooltip: 'Cerrar sesión',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBadge() {
    final roleColor = _getRoleColors()['badgeColor'] as Color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: roleColor.withOpacity(0.3),
        border: Border.all(color: roleColor, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${_userRole?.toUpperCase()}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: roleColor,
        ),
      ),
    );
  }

  String _getRoleLabel(String? role) {
    switch (role) {
      case 'superadmin':
        return 'Control Total';
      case 'owner':
        return 'Administrador';
      case 'empleado':
        return 'Mi Dashboard';
      default:
        return 'Dashboard';
    }
  }

  Map<String, dynamic> _getRoleColors() {
    switch (_userRole) {
      case 'superadmin':
        return {
          'gradient': [const Color(0xFF7C3AED), const Color(0xFF5B21B6)],
          'badgeColor': const Color(0xFFA78BFA),
        };
      case 'owner':
        return {
          'gradient': [const Color(0xFF0F172A), const Color(0xFF1E293B)],
          'badgeColor': const Color(0xFF3B82F6),
        };
      case 'empleado':
        return {
          'gradient': [const Color(0xFF059669), const Color(0xFF047857)],
          'badgeColor': const Color(0xFF10B981),
        };
      default:
        return {
          'gradient': [const Color(0xFF0F172A), const Color(0xFF1E293B)],
          'badgeColor': Colors.grey,
        };
    }
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildStatCard('Ingresos', 'S/ ${_ingresos.toStringAsFixed(2)}', 
              const Color(0xFF10B981), Icons.trending_up, 'text-teal-500'),
            const SizedBox(width: 12),
            _buildStatCard('Gastos', 'S/ ${_gastos.toStringAsFixed(2)}', 
              const Color(0xFFEF4444), Icons.trending_down, 'text-red-500'),
            const SizedBox(width: 12),
            _buildStatCard('Clientes', _clientes.toString(), 
              const Color(0xFF3B82F6), Icons.people, 'text-blue-500'),
            const SizedBox(width: 12),
            _buildStatCard('Productos', _productos.toString(), 
              const Color(0xFFF59E0B), Icons.inventory_2, 'text-amber-500'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon, String colorClass) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSummary() {
    final ganancia = _ingresos - _gastos;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen Financiero',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFinancialItem('Total Ingresos', _ingresos, const Color(0xFF10B981)),
                _buildFinancialItem('Total Gastos', _gastos, const Color(0xFFEF4444)),
                _buildFinancialItem('Ganancia Neta', ganancia, ganancia >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialItem(String label, double value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'S/ ${value.toStringAsFixed(2)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayPerformance() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rendimiento del Día',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.trending_up, color: Color(0xFF10B981), size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ingresos Hoy',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'S/ ${_ingresosDia.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.trending_down, color: Color(0xFFEF4444), size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gastos Hoy',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'S/ ${_gastosDia.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (_gananciaDia >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _gananciaDia >= 0 ? Icons.check_circle : Icons.warning,
                          color: _gananciaDia >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ganancia Hoy',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'S/ ${_gananciaDia.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _gananciaDia >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyComparison() {
    final diferencia = _ingresos - _ingresosAnterior;
    final porcentaje = _ingresosAnterior > 0 ? ((diferencia / _ingresosAnterior) * 100) : 0;
    final esCrecimiento = diferencia >= 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Comparativa Mensual (Últimos 30 días)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ingresos (30 días)',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'S/ ${_ingresos.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: (esCrecimiento ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        esCrecimiento ? '↑' : '↓',
                        style: TextStyle(
                          fontSize: 20,
                          color: esCrecimiento ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${porcentaje.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: esCrecimiento ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                widthFactor: (_ingresosAnterior > 0) ? (_ingresos / _ingresosAnterior).clamp(0, 2) : 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockAlerts() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.warning, color: Color(0xFFEF4444), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alerta: Stock Bajo',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                      Text(
                        '${_productosStockBajo.length} producto(s) con stock bajo',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _productosStockBajo.take(3).map((producto) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto['nombre'] ?? 'N/A',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Stock: ${producto['stock']}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFEF4444),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccess() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Acceso Rápido',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickAccessCardCompact('Ventas', Icons.shopping_cart, const Color(0xFF3B82F6), () => context.go('/dashboard/ventas')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickAccessCardCompact('Gastos', Icons.money_off, const Color(0xFFEF4444), () => context.go('/dashboard/gastos')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickAccessCardCompact('Productos', Icons.inventory_2, const Color(0xFFF59E0B), () => context.go('/dashboard/productos')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickAccessCardCompact('Clientes', Icons.people, const Color(0xFF10B981), () => context.go('/dashboard/clientes')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessAdmin() {
    return _buildQuickAccess();
  }

  Future<void> _exportarReporte() async {
    try {
      final resumenData = {
        'totalVentas': _ingresos,
        'numeroVentas': _ventasCount,
        'promedioVenta': _ventasCount > 0 ? _ingresos / _ventasCount : 0,
        'totalGastos': _gastos,
        'numeroGastos': _gastosCount,
        'promedioGasto': _gastosCount > 0 ? _gastos / _gastosCount : 0,
      };

      await ExcelExportService.exportResumenToExcel(
        resumenData: resumenData,
        nombreArchivo: 'Reporte_${DateTime.now().toIso8601String().split('T')[0]}',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Reporte exportado correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    try {
      // Mostrar diálogo de confirmación
      final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cerrar sesión'),
          content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (shouldLogout == true) {
        // Realizar logout
        await Supabase.instance.client.auth.signOut();
        
        if (mounted) {
          // Navegar al login
          context.go('/login');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cerrar sesión: $e')),
        );
      }
    }
  }

  Widget _buildQuickAccessCard(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessCardCompact(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
