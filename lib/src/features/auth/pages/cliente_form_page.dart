import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/permission_service.dart';

class ClienteFormPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? cliente;

  const ClienteFormPage({Key? key, this.cliente}) : super(key: key);

  @override
  ConsumerState<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends ConsumerState<ClienteFormPage> {
  late TextEditingController _nombreController;
  late TextEditingController _emailController;
  late TextEditingController _telefonoController;
  late TextEditingController _ciudadController;
  late TextEditingController _direccionController;
  final _formKey = GlobalKey<FormState>();
  bool _guardando = false;
  late PermissionService _permissionService;
  String? _userRole;
  late List<Map<String, dynamic>> _empresas;
  String? _empresaSeleccionada;

  @override
  void initState() {
    super.initState();
    _permissionService = PermissionService();
    _nombreController = TextEditingController(text: widget.cliente?['nombre'] ?? '');
    _emailController = TextEditingController(text: widget.cliente?['email'] ?? '');
    _telefonoController = TextEditingController(text: widget.cliente?['telefono'] ?? '');
    _ciudadController = TextEditingController(text: widget.cliente?['ciudad'] ?? '');
    _direccionController = TextEditingController(text: widget.cliente?['direccion'] ?? '');
    _empresas = [];
    _obtenerRolYEmpresas();
  }

  Future<void> _obtenerRolYEmpresas() async {
    try {
      final rol = await _permissionService.obtenerRolActual();
      setState(() => _userRole = rol);
      
      if (rol == 'superadmin') {
        final empresasResponse = await Supabase.instance.client.from('companies').select('id, nombre');
        setState(() => _empresas = List<Map<String, dynamic>>.from(empresasResponse ?? []));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _ciudadController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  Future<void> _guardarCliente() async {
    if (!_formKey.currentState!.validate()) return;

    final puedoGuardar = widget.cliente == null
        ? await _permissionService.puedeCrear('customers')
        : await _permissionService.puedeActualizar('customers');

    if (!puedoGuardar) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No tienes permiso para ${widget.cliente == null ? 'crear' : 'editar'} clientes'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _guardando = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      // Determinar company_id según rol
      late String companyId;
      if (_userRole == 'superadmin') {
        if (_empresaSeleccionada == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('❌ Debes seleccionar una empresa')),
            );
          }
          return;
        }
        companyId = _empresaSeleccionada!;
      } else {
        final userData = await Supabase.instance.client
            .from('users')
            .select('company_id')
            .eq('id', user.id)
            .single();
        companyId = userData['company_id'] as String;
      }

      if (widget.cliente == null) {
        // Crear nuevo cliente
        await Supabase.instance.client.from('customers').insert({
          'nombre': _nombreController.text,
          'email': _emailController.text.isEmpty ? null : _emailController.text,
          'telefono': _telefonoController.text.isEmpty ? null : _telefonoController.text,
          'ciudad': _ciudadController.text.isEmpty ? null : _ciudadController.text,
          'direccion': _direccionController.text.isEmpty ? null : _direccionController.text,
          'company_id': companyId,
          'es_frecuente': false,
          'total_compras': 0,
        });
      } else {
        // Actualizar cliente
        await Supabase.instance.client
            .from('customers')
            .update({
              'nombre': _nombreController.text,
              'email': _emailController.text.isEmpty ? null : _emailController.text,
              'telefono': _telefonoController.text.isEmpty ? null : _telefonoController.text,
              'ciudad': _ciudadController.text.isEmpty ? null : _ciudadController.text,
              'direccion': _direccionController.text.isEmpty ? null : _direccionController.text,
            })
            .eq('id', widget.cliente!['id']);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.cliente == null ? '✅ Cliente creado' : '✅ Cliente actualizado'),
            duration: const Duration(seconds: 2),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cliente == null ? 'Nuevo Cliente' : 'Editar Cliente'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: InputDecoration(
                  labelText: 'Nombre *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Nombre requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefonoController,
                decoration: InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ciudadController,
                decoration: InputDecoration(
                  labelText: 'Ciudad',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.location_city),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _direccionController,
                decoration: InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.home),
                ),
                minLines: 2,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              if (_userRole == 'superadmin' && _empresas.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _empresaSeleccionada,
                  decoration: InputDecoration(
                    labelText: 'Empresa *',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.business),
                  ),
                  items: _empresas.map((e) => DropdownMenuItem(value: e['id'].toString(), child: Text(e['nombre'] ?? 'N/A'))).toList(),
                  onChanged: (value) => setState(() => _empresaSeleccionada = value),
                  validator: _userRole == 'superadmin' ? (value) => value == null ? 'Empresa requerida' : null : null,
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardarCliente,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: _guardando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                        )
                      : Text(widget.cliente == null ? 'Crear Cliente' : 'Guardar Cambios'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
