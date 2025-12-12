import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';
import '../../../shared/widgets/export_button.dart';

class ProductosListPage extends ConsumerStatefulWidget {
  const ProductosListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ProductosListPage> createState() => _ProductosListPageState();
}

class _ProductosListPageState extends ConsumerState<ProductosListPage> {
  String _filterEstado = 'Todos';
  final _searchController = TextEditingController();
  final List<String> _categorias = ['Smartphones', 'Laptops', 'Tablets', 'Wearables', 'Audio', 'Accesorios'];

  late List<Map<String, dynamic>> _productos;
  late List<Map<String, dynamic>> _empresas;
  bool _cargando = true;
  String? _userRole;
  String? _empresaSeleccionada;
  late PermissionService _permissionService;

  late TextEditingController _nombreController;
  late TextEditingController _skuController;
  late TextEditingController _precioController;
  late TextEditingController _stockController;
  String? _categoriaSeleccionada;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController();
    _skuController = TextEditingController();
    _precioController = TextEditingController();
    _stockController = TextEditingController();
    _productos = [];
    _empresas = [];
    _permissionService = PermissionService();
    _obtenerRolYCargar();
  }

  void _obtenerRolYCargar() async {
    try {
      final rol = await _permissionService.obtenerRolActual();
      setState(() => _userRole = rol);
      _cargarProductos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nombreController.dispose();
    _skuController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _cargarProductos() async {
    try {
      setState(() => _cargando = true);
      final response = await Supabase.instance.client.from('products').select().order('nombre', ascending: true);
      // Cargar empresas para superadmin
      late List<Map<String, dynamic>> empresas = [];
      if (_userRole == 'superadmin') {
        final empresasResponse = await Supabase.instance.client.from('companies').select('id, nombre');
        empresas = List<Map<String, dynamic>>.from(empresasResponse ?? []);
      }
      setState(() {
        _productos = List<Map<String, dynamic>>.from(response);
        _empresas = empresas;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'Activo': return Colors.green;
      case 'Stock Bajo': return Colors.orange;
      case 'Agotado': return Colors.red;
      default: return Colors.grey;
    }
  }

  double _calcularMargen(double venta, double costo) {
    if (venta == 0) return 0;
    return ((venta - costo) / venta * 100);
  }

  void _mostrarFormularioNuevoProducto() async {
    // Validar permiso
    final puedeCrear = await _permissionService.puedeCrear('products');
    if (!puedeCrear) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No tienes permiso para crear productos'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    _nombreController.clear();
    _skuController.clear();
    _precioController.clear();
    _stockController.clear();
    _categoriaSeleccionada = null;
    _empresaSeleccionada = null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Nuevo Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _nombreController, decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _skuController, decoration: const InputDecoration(labelText: 'SKU', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _categoriaSeleccionada,
                  decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (value) => setStateDialog(() => _categoriaSeleccionada = value),
                ),
                const SizedBox(height: 12),
                TextField(controller: _precioController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                if (_userRole == 'superadmin' && _empresas.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: _empresaSeleccionada,
                    decoration: const InputDecoration(labelText: 'Empresa', border: OutlineInputBorder()),
                    items: _empresas.map((e) => DropdownMenuItem(value: e['id'].toString(), child: Text(e['nombre'] ?? 'N/A'))).toList(),
                    onChanged: (value) => setStateDialog(() => _empresaSeleccionada = value),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (_nombreController.text.isEmpty || _skuController.text.isEmpty || _categoriaSeleccionada == null || _precioController.text.isEmpty || _stockController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Completa todos los campos')));
                  return;
                }
                if (_userRole == 'superadmin' && _empresaSeleccionada == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Debes seleccionar una empresa')));
                  return;
                }
                try {
                  final user = Supabase.instance.client.auth.currentUser;
                  if (user == null) throw 'Usuario no autenticado';
                  
                  // Determinar company_id según rol
                  late String companyId;
                  if (_userRole == 'superadmin') {
                    companyId = _empresaSeleccionada!;
                  } else {
                    final userResponse = await Supabase.instance.client
                        .from('users')
                        .select('company_id')
                        .eq('id', user.id)
                        .single();
                    companyId = userResponse['company_id'].toString();
                  }
                  
                  await Supabase.instance.client.from('products').insert({
                    'nombre': _nombreController.text,
                    'sku': _skuController.text,
                    'categoria': _categoriaSeleccionada,
                    'precio': double.parse(_precioController.text),
                    'stock': int.parse(_stockController.text),
                    'company_id': companyId,
                  });
                  if (mounted) {
                    Navigator.pop(context);
                    _nombreController.clear();
                    _skuController.clear();
                    _precioController.clear();
                    _stockController.clear();
                    _categoriaSeleccionada = null;
                    _empresaSeleccionada = null;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ Producto registrado'), duration: const Duration(seconds: 2)));
                    _cargarProductos();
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

  void _mostrarDetallesProducto(Map<String, dynamic> producto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Nombre: ${producto['nombre']}'),
              Text('SKU: ${producto['sku']}'),
              Text('Categoría: ${producto['categoria']}'),
              Text('Venta: S/ ${(producto['precio'] ?? 0).toStringAsFixed(2)}'),
              Text('Stock: ${producto['stock']}'),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  void _mostrarFormularioEditarProducto(Map<String, dynamic> producto) {
    _nombreController.text = producto['nombre'] ?? '';
    _skuController.text = producto['sku'] ?? '';
    _categoriaSeleccionada = producto['categoria'];
    _precioController.text = (producto['precio'] ?? '').toString();
    _stockController.text = (producto['stock'] ?? '').toString();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _nombreController, decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _skuController, decoration: const InputDecoration(labelText: 'SKU', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _categoriaSeleccionada,
                  decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (value) => setStateDialog(() => _categoriaSeleccionada = value),
                ),
                const SizedBox(height: 12),
                TextField(controller: _precioController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock', border: OutlineInputBorder())),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await Supabase.instance.client.from('products').update({
                    'nombre': _nombreController.text,
                    'sku': _skuController.text,
                    'categoria': _categoriaSeleccionada,
                    'precio': double.parse(_precioController.text),
                    'stock': int.parse(_stockController.text),
                    'updated_at': DateTime.now().toIso8601String(),
                  }).eq('id', producto['id']);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Actualizado'), duration: Duration(seconds: 2)));
                    _cargarProductos();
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

  void _eliminarProducto(Map<String, dynamic> producto) async {
    // Validar permisos
    final puedeBorrar = await _permissionService.puedeEliminar('productos');
    if (!puedeBorrar) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No tienes permiso para eliminar productos'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar'),
        content: Text('¿Eliminar ${producto['nombre']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                await Supabase.instance.client.from('products').delete().eq('id', producto['id']);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Eliminado'), duration: Duration(seconds: 2)));
                  _cargarProductos();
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
        title: const Text('Productos'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarProductos),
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
                      hintText: 'Buscar...',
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
                        ...['Todos', 'Activo', 'Stock Bajo', 'Agotado'].map((estado) {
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
                          data: _productos,
                          tipoExportacion: 'productos',
                          nombreArchivo: 'Productos_${DateTime.now().toIso8601String().split('T')[0]}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _productos.isEmpty
                      ? const Center(child: Text('No hay productos'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _productos.length,
                          itemBuilder: (context, index) {
                            final producto = _productos[index];
                            final coincideEstado = _filterEstado == 'Todos' || (producto['estado'] ?? '') == _filterEstado;
                            final coincideBusqueda = _searchController.text.isEmpty ||
                                (producto['nombre'] ?? '').toLowerCase().contains(_searchController.text.toLowerCase()) ||
                                (producto['sku'] ?? '').toLowerCase().contains(_searchController.text.toLowerCase());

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
                                              Text(producto['nombre'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              Text('SKU: ${producto['sku'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        Chip(label: Text(producto['estado'] ?? 'Activo', style: const TextStyle(color: Colors.white, fontSize: 12)), backgroundColor: _getEstadoColor(producto['estado'] ?? 'Activo')),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Stock: ${producto['stock'] ?? 0}', style: const TextStyle(fontSize: 12)),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text('Precio: S/ ${((producto['precio'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton.icon(icon: const Icon(Icons.visibility, size: 16), label: const Text('Ver'), onPressed: () => _mostrarDetallesProducto(producto)),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(icon: const Icon(Icons.edit, size: 16), label: const Text('Editar'), onPressed: () => _mostrarFormularioEditarProducto(producto)),
                                        const SizedBox(width: 8),
                                        // Botón eliminar solo si es superadmin
                                        if (_userRole == 'superadmin')
                                          ElevatedButton.icon(icon: const Icon(Icons.delete, size: 16), label: const Text('Eliminar'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => _eliminarProducto(producto)),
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
      floatingActionButton: (_userRole == 'superadmin' || _userRole == 'owner')
          ? FloatingActionButton(
              onPressed: _mostrarFormularioNuevoProducto,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
