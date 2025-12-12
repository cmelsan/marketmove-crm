import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductoFormPage extends ConsumerStatefulWidget {
  final String? productoId;

  const ProductoFormPage({Key? key, this.productoId}) : super(key: key);

  @override
  ConsumerState<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends ConsumerState<ProductoFormPage> {
  late TextEditingController _nombreController;
  late TextEditingController _skuController;
  late TextEditingController _precioCostoController;
  late TextEditingController _precioVentaController;
  late TextEditingController _stockController;
  final _formKey = GlobalKey<FormState>();

  String _categoriaSeleccionada = 'Smartphones';

  final List<String> _categorias = [
    'Smartphones',
    'Laptops',
    'Tablets',
    'Accesorios',
    'Wearables',
    'Audio',
  ];

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController();
    _skuController = TextEditingController();
    _precioCostoController = TextEditingController();
    _precioVentaController = TextEditingController();
    _stockController = TextEditingController();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _skuController.dispose();
    _precioCostoController.dispose();
    _precioVentaController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  double _calcularMargen() {
    final costo = double.tryParse(_precioCostoController.text) ?? 0;
    final venta = double.tryParse(_precioVentaController.text) ?? 0;
    if (venta == 0) return 0;
    return ((venta - costo) / venta * 100);
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto guardado correctamente')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productoId == null ? 'Nuevo Producto' : 'Editar Producto'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nombre
                Text(
                  'Nombre del Producto',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nombreController,
                  decoration: InputDecoration(
                    hintText: 'Ej: iPhone 15',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) => value?.isEmpty ?? true ? 'Nombre requerido' : null,
                ),
                const SizedBox(height: 24),

                // SKU
                Text(
                  'SKU',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _skuController,
                  decoration: InputDecoration(
                    hintText: 'Ej: APL-IF15',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) => value?.isEmpty ?? true ? 'SKU requerido' : null,
                ),
                const SizedBox(height: 24),

                // Categoría
                Text(
                  'Categoría',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _categoriaSeleccionada,
                  items: _categorias.map((categoria) {
                    return DropdownMenuItem(
                      value: categoria,
                      child: Text(categoria),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _categoriaSeleccionada = value ?? 'Smartphones');
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Precio de Costo y Precio de Venta
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Precio Costo',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _precioCostoController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '0.00',
                              prefixText: 'S/ ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Requerido';
                              if (double.tryParse(value!) == null) return 'Inválido';
                              return null;
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Precio Venta',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _precioVentaController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '0.00',
                              prefixText: 'S/ ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Requerido';
                              if (double.tryParse(value!) == null) return 'Inválido';
                              return null;
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stock
                Text(
                  'Stock Disponible',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Stock requerido';
                    if (int.tryParse(value!) == null) return 'Debe ser un número entero';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Resumen
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Margen de Ganancia:'),
                            Text(
                              '${_calcularMargen().toStringAsFixed(2)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Precio Venta:'),
                            Text(
                              'S/ ${double.tryParse(_precioVentaController.text)?.toStringAsFixed(2) ?? '0.00'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Botones
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.black,
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _guardar,
                        child: const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
