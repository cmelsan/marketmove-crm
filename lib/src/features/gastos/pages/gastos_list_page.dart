import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';
import '../../../shared/widgets/export_button.dart';

class GastosListPage extends ConsumerStatefulWidget {
  const GastosListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<GastosListPage> createState() => _GastosListPageState();
}

class _GastosListPageState extends ConsumerState<GastosListPage> {
  String _filterEstado = 'Todos';
  final _searchController = TextEditingController();

  late List<Map<String, dynamic>> _gastos;
  late List<Map<String, dynamic>> _empresas;
  bool _cargando = true;
  String? _userRole;
  late PermissionService _permissionService;

  late TextEditingController _cantidadController;
  late TextEditingController _montoController;
  late TextEditingController _descripcionController;
  String _categoriaSeleccionada = 'Servicios';
  String _metodoPago = 'efectivo';
  String _estadoSeleccionado = 'aprobado';
  String? _empresaSeleccionada;

  final List<String> _categorias = ['Servicios', 'Suministros', 'Mantenimiento', 'Capacitación', 'Otros'];

  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _montoController = TextEditingController();
    _descripcionController = TextEditingController();
    _gastos = [];
    _empresas = [];
    _permissionService = PermissionService();
    _obtenerRolYCargar();
  }

  void _obtenerRolYCargar() async {
    try {
      final rol = await _permissionService.obtenerRolActual();
      setState(() => _userRole = rol);
      _cargarGastos();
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
    _descripcionController.dispose();
    super.dispose();
  }

  void _cargarGastos() async {
    try {
      setState(() => _cargando = true);
      
      final gastosResponse = await Supabase.instance.client
          .from('expenses')
          .select()
          .order('fecha', ascending: false);
      
      final empresasResponse = await Supabase.instance.client
          .from('companies')
          .select()
          .order('nombre', ascending: true);
      
      setState(() {
        _gastos = List<Map<String, dynamic>>.from(gastosResponse);
        _empresas = List<Map<String, dynamic>>.from(empresasResponse);
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobado': return Colors.green;
      case 'pendiente': return Colors.orange;
      case 'rechazado': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _mostrarFormularioNuevaGasto() {
    _cantidadController.clear();
    _montoController.clear();
    _descripcionController.clear();
    _categoriaSeleccionada = 'Servicios';
    _metodoPago = 'efectivo';
    _estadoSeleccionado = 'aprobado';
    _empresaSeleccionada = null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Nuevo Gasto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _categoriaSeleccionada,
                  decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (value) => setStateDialog(() => _categoriaSeleccionada = value ?? 'Servicios'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cantidadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder()),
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
                  items: ['aprobado', 'pendiente', 'rechazado']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setStateDialog(() => _estadoSeleccionado = value ?? 'aprobado'),
                ),
                if (_userRole == 'superadmin')
                  const SizedBox(height: 12),
                if (_userRole == 'superadmin')
                  DropdownButtonFormField<String>(
                    value: _empresaSeleccionada,
                    decoration: const InputDecoration(labelText: 'Empresa', border: OutlineInputBorder()),
                    items: _empresas.map((empresa) => DropdownMenuItem(
                      value: empresa['id'].toString(),
                      child: Text(empresa['nombre']),
                    )).toList(),
                    onChanged: (value) => setStateDialog(() => _empresaSeleccionada = value),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (_montoController.text.isEmpty || _cantidadController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Completa todos los campos')));
                  return;
                }
                try {
                  final user = Supabase.instance.client.auth.currentUser;
                  if (user == null) throw 'Usuario no autenticado';
                  
                  // Determinar company_id según rol
                  String? companyId;
                  if (_userRole == 'superadmin') {
                    if (_empresaSeleccionada == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('❌ Debes seleccionar una empresa'))
                      );
                      return;
                    }
                    companyId = _empresaSeleccionada;
                  } else {
                    final userResponse = await Supabase.instance.client
                        .from('users')
                        .select('company_id')
                        .eq('id', user.id)
                        .single();
                    companyId = userResponse['company_id'];
                  }
                  
                  await Supabase.instance.client.from('expenses').insert({
                    'categoria': _categoriaSeleccionada,
                    'cantidad': int.parse(_cantidadController.text),
                    'monto': double.parse(_montoController.text),
                    'metodo_pago': _metodoPago,
                    'descripcion': _descripcionController.text,
                    'estado': _estadoSeleccionado,
                    'fecha': DateTime.now().toIso8601String(),
                    'company_id': companyId,
                    'user_id': user.id,
                  });

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Gasto registrado'), duration: Duration(seconds: 2)));
                    _cargarGastos();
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

  void _mostrarDetallesGasto(Map<String, dynamic> gasto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles de Gasto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID: ${gasto['id']}'),
              Text('Categoría: ${gasto['categoria']}'),
              Text('Descripción: ${gasto['descripcion'] ?? 'N/A'}'),
              Text('Cantidad: ${gasto['cantidad']}'),
              Text('Monto: S/ ${(gasto['monto'] ?? 0).toString()}'),
              Text('Método Pago: ${gasto['metodo_pago']}'),
              Text('Estado: ${gasto['estado']}'),
              Text('Fecha: ${gasto['fecha']}'),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  void _eliminarGasto(Map<String, dynamic> gasto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Gasto'),
        content: const Text('¿Estás seguro de eliminar este gasto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                await Supabase.instance.client.from('expenses').delete().eq('id', gasto['id']);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Gasto eliminado'), duration: Duration(seconds: 2)));
                  _cargarGastos();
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
        title: const Text('Gastos'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarGastos),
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
                      hintText: 'Buscar por categoría...',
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
                        ...['Todos', 'aprobado', 'pendiente', 'rechazado'].map((estado) {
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
                          data: _gastos,
                          tipoExportacion: 'gastos',
                          nombreArchivo: 'Gastos_${DateTime.now().toIso8601String().split('T')[0]}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _gastos.isEmpty
                      ? const Center(child: Text('No hay gastos registrados'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _gastos.length,
                          itemBuilder: (context, index) {
                            final gasto = _gastos[index];
                            final coincideEstado = _filterEstado == 'Todos' || (gasto['estado'] ?? '').toString().toLowerCase() == _filterEstado.toLowerCase();
                            final coincideBusqueda = _searchController.text.isEmpty ||
                                (gasto['categoria']?.toString() ?? '').toLowerCase().contains(_searchController.text.toLowerCase());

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
                                              Text('Categoría: ${gasto['categoria']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              Text('Descripción: ${gasto['descripcion'] ?? 'N/A'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        Chip(label: Text((gasto['estado'] ?? 'pendiente').toString().toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)), backgroundColor: _getEstadoColor(gasto['estado'].toString())),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Cantidad: ${gasto['cantidad']}', style: const TextStyle(fontSize: 12)),
                                            Text('Método: ${gasto['metodo_pago']}', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text('Total: S/ ${(gasto['monto'] ?? 0).toString()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                            Text('Fecha: ${gasto['fecha']?.toString().split('T')[0] ?? 'N/A'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton.icon(icon: const Icon(Icons.visibility, size: 16), label: const Text('Ver'), onPressed: () => _mostrarDetallesGasto(gasto)),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(icon: const Icon(Icons.delete, size: 16), label: const Text('Eliminar'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => _eliminarGasto(gasto)),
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
        onPressed: _mostrarFormularioNuevaGasto,
        child: const Icon(Icons.add),
      ),
    );
  }
}
