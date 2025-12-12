import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';

class ClientesListPage extends ConsumerStatefulWidget {
  const ClientesListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ClientesListPage> createState() => _ClientesListPageState();
}

class _ClientesListPageState extends ConsumerState<ClientesListPage> {
  final _searchController = TextEditingController();
  late List<Map<String, dynamic>> _clientes;
  bool _cargando = true;
  String? _userRole;
  late PermissionService _permissionService;

  @override
  void initState() {
    super.initState();
    _clientes = [];
    _permissionService = PermissionService();
    _obtenerRolYCargar();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _obtenerRolYCargar() async {
    try {
      // Obtener rol del usuario actual
      final rol = await _permissionService.obtenerRolActual();
      setState(() => _userRole = rol);
      _cargarClientes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener rol: $e')),
        );
      }
    }
  }

  void _cargarClientes() async {
    try {
      setState(() => _cargando = true);
      final response = await Supabase.instance.client
          .from('customers')
          .select()
          .order('nombre', ascending: true);
      setState(() {
        _clientes = List<Map<String, dynamic>>.from(response);
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _eliminarCliente(String id) async {
    try {
      // Validar permisos
      final puedeBorrar = await _permissionService.puedeEliminar('customers');
      if (!puedeBorrar) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No tienes permiso para eliminar clientes'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      await Supabase.instance.client.from('customers').delete().eq('id', id);
      _cargarClientes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cliente eliminado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarClientes),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Info del rol del usuario
                if (_userRole != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.blue.shade50,
                    child: Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Rol: $_userRole',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar clientes...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total de clientes: ${_clientes.length}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      // Botón crear si es superadmin u owner
                      if (_userRole == 'superadmin' || _userRole == 'owner')
                        ElevatedButton.icon(
                          onPressed: () {
                            context.push('/dashboard/clientes/nuevo');
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Nuevo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _clientes.isEmpty
                      ? const Center(child: Text('No hay clientes'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _clientes.length,
                          itemBuilder: (context, index) {
                            final cliente = _clientes[index];
                            final coincide = _searchController.text.isEmpty ||
                                (cliente['nombre'] ?? '')
                                    .toLowerCase()
                                    .contains(_searchController.text.toLowerCase()) ||
                                (cliente['email'] ?? '')
                                    .toLowerCase()
                                    .contains(_searchController.text.toLowerCase());

                            if (!coincide) return const SizedBox.shrink();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(
                                  cliente['nombre'] ?? 'Sin nombre',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('📧 ${cliente['email'] ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text('📱 ${cliente['telefono'] ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text('📍 ${cliente['ciudad'] ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                                trailing: SizedBox(
                                  width: 120,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'S/ ${((cliente['total_compras'] ?? 0) as num).toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            '${cliente['es_frecuente'] == true ? '⭐ Frecuente' : 'Cliente'}',
                                            style: const TextStyle(fontSize: 10, color: Colors.amber),
                                          ),
                                        ],
                                      ),
                                      // Botones delete/edit si es superadmin u owner
                                      if (_userRole == 'superadmin' || _userRole == 'owner')
                                        PopupMenuButton(
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              child: const Text('Editar'),
                                              onTap: () {
                                                context.push(
                                                  '/dashboard/clientes/editar',
                                                  extra: cliente,
                                                );
                                              },
                                            ),
                                            PopupMenuItem(
                                              child: const Text(
                                                'Eliminar',
                                                style: TextStyle(color: Colors.red),
                                              ),
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text('Eliminar cliente'),
                                                    content: const Text(
                                                        '¿Estás seguro de eliminar este cliente?'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(context),
                                                        child: const Text('Cancelar'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.pop(context);
                                                          _eliminarCliente(cliente['id']);
                                                        },
                                                        child: const Text(
                                                          'Eliminar',
                                                          style:
                                                              TextStyle(color: Colors.red),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                          child: const Icon(Icons.more_vert),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                )
              ],
            ),
    );
  }
}
