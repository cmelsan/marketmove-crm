import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VentaFormPage extends ConsumerStatefulWidget {
  final String? ventaId;

  const VentaFormPage({Key? key, this.ventaId}) : super(key: key);

  @override
  ConsumerState<VentaFormPage> createState() => _VentaFormPageState();
}

class _VentaFormPageState extends ConsumerState<VentaFormPage> {
  late TextEditingController _cantidadController;
  late TextEditingController _montoController;
  final _formKey = GlobalKey<FormState>();

  String? _clienteSeleccionado;
  String? _productoSeleccionado;
  String _metodoPagoSeleccionado = 'efectivo';

  List<Map<String, dynamic>> _clientes = [];
  List<Map<String, dynamic>> _productos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _montoController = TextEditingController();
    _cargarDatos();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  void _cargarDatos() async {
    try {
      setState(() => _cargando = true);
      final clientesResponse = await Supabase.instance.client.from('customers').select();
      final productosResponse = await Supabase.instance.client.from('products').select();
      
      setState(() {
        _clientes = List<Map<String, dynamic>>.from(clientesResponse);
        _productos = List<Map<String, dynamic>>.from(productosResponse);
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_clienteSeleccionado == null || _productoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona cliente y producto')));
      return;
    }

    try {
      final cantidad = int.parse(_cantidadController.text);
      final monto = double.parse(_montoController.text);
      
      await Supabase.instance.client.from('sales').insert({
        'customer_id': _clienteSeleccionado,
        'product_id': _productoSeleccionado,
        'cantidad': cantidad,
        'monto': monto,
        'metodo_pago': _metodoPagoSeleccionado,
        'estado': 'completada',
        'fecha': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Venta guardada')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nueva Venta')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Venta')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cliente', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _clienteSeleccionado,
                  items: _clientes.map((cliente) {
                    return DropdownMenuItem(
                      value: cliente['id'].toString(),
                      child: Text(cliente['nombre'] ?? 'Sin nombre'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _clienteSeleccionado = value),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                  validator: (value) => value == null ? 'Selecciona cliente' : null,
                ),
                const SizedBox(height: 24),

                Text('Producto', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _productoSeleccionado,
                  items: _productos.map((producto) {
                    return DropdownMenuItem(
                      value: producto['id'].toString(),
                      child: Text(producto['nombre'] ?? 'Sin nombre'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _productoSeleccionado = value),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                  validator: (value) => value == null ? 'Selecciona producto' : null,
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cantidad', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _cantidadController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Requerido';
                              if (int.tryParse(value!) == null) return 'Inválido';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Monto', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _montoController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Requerido';
                              if (double.tryParse(value!) == null) return 'Inválido';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Text('Método de Pago', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _metodoPagoSeleccionado,
                  items: const [
                    DropdownMenuItem(value: 'efectivo', child: Text('Efectivo')),
                    DropdownMenuItem(value: 'tarjeta', child: Text('Tarjeta')),
                    DropdownMenuItem(value: 'transferencia', child: Text('Transferencia')),
                  ],
                  onChanged: (value) => setState(() => _metodoPagoSeleccionado = value ?? 'efectivo'),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Venta'),
                    onPressed: _guardar,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
