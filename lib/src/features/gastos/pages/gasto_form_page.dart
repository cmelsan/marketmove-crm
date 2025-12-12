import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GastoFormPage extends ConsumerStatefulWidget {
  final String? gastoId;

  const GastoFormPage({Key? key, this.gastoId}) : super(key: key);

  @override
  ConsumerState<GastoFormPage> createState() => _GastoFormPageState();
}

class _GastoFormPageState extends ConsumerState<GastoFormPage> {
  late TextEditingController _descripcionController;
  late TextEditingController _montoController;
  final _formKey = GlobalKey<FormState>();

  String _categoriaSeleccionada = 'Servicios';
  String _metodoPagoSeleccionado = 'efectivo';
  final List<String> _categorias = ['Servicios', 'Suministros', 'Mantenimiento', 'Capacitación', 'Otros'];

  @override
  void initState() {
    super.initState();
    _descripcionController = TextEditingController();
    _montoController = TextEditingController();
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  void _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final monto = double.parse(_montoController.text);
      
      await Supabase.instance.client.from('expenses').insert({
        'categoria': _categoriaSeleccionada,
        'descripcion': _descripcionController.text,
        'monto': monto,
        'metodo_pago': _metodoPagoSeleccionado,
        'estado': 'aprobado',
        'fecha': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Gasto guardado')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Gasto')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Categoría', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _categoriaSeleccionada,
                  items: _categorias.map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: (value) => setState(() => _categoriaSeleccionada = value ?? 'Servicios'),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                ),
                const SizedBox(height: 24),

                Text('Descripción', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descripcionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                  validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
                ),
                const SizedBox(height: 24),

                Text('Monto', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _montoController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), prefixText: 'S/ '),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Requerido';
                    if (double.tryParse(value!) == null) return 'Inválido';
                    return null;
                  },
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
                    label: const Text('Guardar Gasto'),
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
