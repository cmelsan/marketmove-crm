import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';
import '../../../shared/widgets/export_button.dart';

class VentasListPage extends ConsumerStatefulWidget {
  const VentasListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<VentasListPage> createState() => _VentasListPageState();
}

class _VentasListPageState extends ConsumerState<VentasListPage> {
  String _filterEstado = 'Todos';
  final _searchController = TextEditingController();

  late List<Map<String, dynamic>> _ventas;
  late List<Map<String, dynamic>> _clientes;
  late List<Map<String, dynamic>> _productos;
  late List<Map<String, dynamic>> _empresas;
  bool _cargando = true;
  String? _userRole;
  late PermissionService _permissionService;

  late TextEditingController _cantidadController;
  late TextEditingController _montoController;
  String? _clienteSeleccionado;
  String? _productoSeleccionado;
  String? _empresaSeleccionada;
  String _estadoSeleccionado = 'completada';
  String _metodoPago = 'efectivo';

  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _montoController = TextEditingController();
    _ventas = [];
    _clientes = [];
    _productos = [];
    _empresas = [];
    _permissionService = PermissionService();
    _obtenerRolYCargar();
  }

  void _obtenerRolYCargar() async {
    try {
      final rol = await _permissionService.obtenerRolActual();
      setState(() => _userRole = rol);
      _cargarDatos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener rol: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cantidadController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  void _cargarDatos() async {
    try {
      setState(() => _cargando = true);
      
      // Cargar clientes desde Supabase
      final clientesResponse = await Supabase.instance.client
          .from('customers')
          .select()
          .order('nombre', ascending: true);
      
      // Cargar productos desde Supabase
      final productosResponse = await Supabase.instance.client
          .from('products')
          .select()
          .order('nombre', ascending: true);
      
      // Cargar empresas desde Supabase
      final empresasResponse = await Supabase.instance.client
          .from('companies')
          .select()
          .order('nombre', ascending: true);
      
      // Cargar ventas desde Supabase
      final ventasResponse = await Supabase.instance.client
          .from('sales')
          .select()
          .order('fecha', ascending: false);
      
      setState(() {
        _clientes = List<Map<String, dynamic>>.from(clientesResponse);
        _productos = List<Map<String, dynamic>>.from(productosResponse);
        _empresas = List<Map<String, dynamic>>.from(empresasResponse);
        _ventas = List<Map<String, dynamic>>.from(ventasResponse);
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    }
  }

  String _obtenerNombreCliente(String clienteId) {
    try {
      final cliente = _clientes.firstWhere((c) => c['id'] == clienteId);
      return cliente['nombre'] ?? clienteId;
    } catch (e) {
      return clienteId;
    }
  }

  String _obtenerNombreProducto(String productoId) {
    try {
      final producto = _productos.firstWhere((p) => p['id'] == productoId);
      return producto['nombre'] ?? productoId;
    } catch (e) {
      return productoId;
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'completada': return Colors.green;
      case 'pendiente': return Colors.orange;
      case 'cancelada': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _mostrarFormularioNuevaVenta() {
    _cantidadController.clear();
    _montoController.clear();
    _clienteSeleccionado = null;
    _productoSeleccionado = null;
    _empresaSeleccionada = null;
    _estadoSeleccionado = 'completada';
    _metodoPago = 'efectivo';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Nueva Venta'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _clienteSeleccionado,
                  decoration: const InputDecoration(labelText: 'Cliente', border: OutlineInputBorder()),
                  items: _clientes.map((c) => DropdownMenuItem(value: c['id'].toString(), child: Text(c['nombre'] ?? 'Sin nombre'))).toList(),
                  onChanged: (value) => setStateDialog(() => _clienteSeleccionado = value),
                ),
                const SizedBox(height: 12),
                if (_userRole == 'superadmin')
                  DropdownButtonFormField<String>(
                    value: _empresaSeleccionada,
                    decoration: const InputDecoration(labelText: 'Empresa', border: OutlineInputBorder()),
                    items: _empresas.map((e) => DropdownMenuItem(value: e['id'].toString(), child: Text(e['nombre'] ?? 'Sin nombre'))).toList(),
                    onChanged: (value) => setStateDialog(() => _empresaSeleccionada = value),
                  ),
                if (_userRole == 'superadmin')
                  const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _productoSeleccionado,
                  decoration: const InputDecoration(labelText: 'Producto', border: OutlineInputBorder()),
                  items: _productos.map((p) => DropdownMenuItem(value: p['id'].toString(), child: Text(p['nombre'] ?? 'Sin nombre'))).toList(),
                  onChanged: (value) => setStateDialog(() => _productoSeleccionado = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cantidadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder()),
                  onChanged: (value) => setStateDialog(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _montoController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Monto', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _metodoPago,
                  decoration: const InputDecoration(labelText: 'Método de Pago', border: OutlineInputBorder()),
                  items: ['efectivo', 'tarjeta', 'transferencia']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setStateDialog(() => _metodoPago = value ?? 'efectivo'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _estadoSeleccionado,
                  decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
                  items: ['completada', 'pendiente', 'cancelada']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setStateDialog(() => _estadoSeleccionado = value ?? 'completada'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (_clienteSeleccionado == null || _productoSeleccionado == null || _cantidadController.text.isEmpty || _montoController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Completa todos los campos')));
                  return;
                }
                try {
                  final cantidad = int.parse(_cantidadController.text);
                  final monto = double.parse(_montoController.text);
                  final precioUnitario = monto / cantidad;
                  
                  // Obtener el usuario actual para user_id
                  final user = Supabase.instance.client.auth.currentUser;
                  if (user == null) throw Exception('Usuario no autenticado');
                  
                  // Determinar company_id basado en el rol
                  String? companyId;
                  if (_userRole == 'superadmin') {
                    // Para superadmin, usar la empresa seleccionada
                    if (_empresaSeleccionada == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Debes seleccionar una empresa')));
                      return;
                    }
                    companyId = _empresaSeleccionada;
                  } else {
                    // Para owner/empleado, obtener su company_id
                    final userResponse = await Supabase.instance.client
                        .from('users')
                        .select('company_id')
                        .eq('id', user.id)
                        .single();
                    companyId = userResponse['company_id'];
                  }

                  await Supabase.instance.client.from('sales').insert({
                    'cliente_id': _clienteSeleccionado,
                    'product_id': _productoSeleccionado,
                    'cantidad': cantidad,
                    'precio_unitario': precioUnitario,
                    'monto': monto,
                    'metodo_pago': _metodoPago,
                    'estado': _estadoSeleccionado,
                    'fecha': DateTime.now().toIso8601String(),
                    'company_id': companyId,
                    'user_id': user.id,
                  });

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Venta registrada'), duration: Duration(seconds: 2)));
                    _cargarDatos();
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetallesVenta(Map<String, dynamic> venta) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles de Venta'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID: ${venta['id']}'),
              Text('Cliente: ${_obtenerNombreCliente(venta['cliente_id'])}'),
              Text('Producto: ${_obtenerNombreProducto(venta['product_id'])}'),
              Text('Cantidad: ${venta['cantidad']}'),
              Text('Precio Unitario: S/ ${(venta['precio_unitario'] ?? 0).toString()}'),
              Text('Monto Total: S/ ${(venta['monto'] ?? 0).toString()}'),
              Text('Método Pago: ${venta['metodo_pago']}'),
              Text('Estado: ${venta['estado']}'),
              Text('Fecha: ${venta['fecha']}'),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  void _eliminarVenta(Map<String, dynamic> venta) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Venta'),
        content: const Text('¿Estás seguro de eliminar esta venta?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                await Supabase.instance.client.from('sales').delete().eq('id', venta['id']);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Venta eliminada'), duration: Duration(seconds: 2)));
                  _cargarDatos();
                }
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventas'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarDatos),
          IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/dashboard')),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por cliente...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        const Text('Estado:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        ...['Todos', 'completada', 'pendiente', 'cancelada'].map((estado) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(estado),
                              selected: _filterEstado == estado,
                              onSelected: (selected) => setState(() => _filterEstado = estado),
                            ),
                          );
                        }).toList(),
                        const SizedBox(width: 16),
                        ExportButton(
                          label: 'Exportar',
                          icon: Icons.download,
                          data: _ventas,
                          tipoExportacion: 'ventas',
                          nombreArchivo: 'Ventas_${DateTime.now().toIso8601String().split('T')[0]}',
                          onSuccess: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✓ Archivo descargado correctamente'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          onError: (error) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $error'),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _ventas.isEmpty
                      ? const Center(child: Text('No hay ventas registradas'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _ventas.length,
                          itemBuilder: (context, index) {
                            final venta = _ventas[index];
                            final coincideEstado = _filterEstado == 'Todos' || (venta['estado'] ?? '').toString().toLowerCase() == _filterEstado.toLowerCase();
                            final coincideBusqueda = _searchController.text.isEmpty ||
                                _obtenerNombreCliente(venta['cliente_id']).toLowerCase().contains(_searchController.text.toLowerCase());

                            if (!coincideEstado || !coincideBusqueda) return const SizedBox.shrink();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Cliente: ${_obtenerNombreCliente(venta['cliente_id'])}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              Text('Producto: ${_obtenerNombreProducto(venta['product_id'])}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        Chip(label: Text((venta['estado'] ?? 'pendiente').toString().toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)), backgroundColor: _getEstadoColor(venta['estado'].toString())),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Cantidad: ${venta['cantidad']}', style: const TextStyle(fontSize: 12)),
                                            Text('Método: ${venta['metodo_pago']}', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text('Total: S/ ${(venta['monto'] ?? 0).toString()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                            Text('Fecha: ${venta['fecha']?.toString().split('T')[0] ?? 'N/A'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton.icon(icon: const Icon(Icons.visibility, size: 16), label: const Text('Ver'), onPressed: () => _mostrarDetallesVenta(venta)),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(icon: const Icon(Icons.delete, size: 16), label: const Text('Eliminar'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => _eliminarVenta(venta)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarFormularioNuevaVenta,
        child: const Icon(Icons.add),
      ),
    );
  }
}
