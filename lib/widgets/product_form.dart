import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/product_service.dart';

class ProductForm extends StatefulWidget {
  final ProductService productService;
  final Producto? productoInicial;
  final Function(Producto) onSave;

  const ProductForm({
    super.key,
    required this.productService,
    this.productoInicial,
    required this.onSave,
  });

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _categoriaController;
  late TextEditingController _precioController;
  late TextEditingController _cantidadController;
  late TextEditingController _cantidadMinimaController;
  late TextEditingController _codigoBarrasController;

  @override
  void initState() {
    super.initState();
    final producto = widget.productoInicial;
    _nombreController = TextEditingController(text: producto?.nombre ?? '');
    _descripcionController = TextEditingController(text: producto?.descripcion ?? '');
    _categoriaController = TextEditingController(text: producto?.categoria ?? '');
    _precioController = TextEditingController(text: producto?.precio.toString() ?? '0');
    _cantidadController = TextEditingController(text: producto?.cantidad.toString() ?? '0');
    _cantidadMinimaController = TextEditingController(
      text: producto?.cantidadMinima.toString() ?? '0',
    );
    _codigoBarrasController = TextEditingController(text: producto?.codigoBarras ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _categoriaController.dispose();
    _precioController.dispose();
    _cantidadController.dispose();
    _cantidadMinimaController.dispose();
    _codigoBarrasController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final ahora = DateTime.now();
      final producto = Producto(
        id: widget.productoInicial?.id ?? ahora.millisecondsSinceEpoch.toString(),
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoria: _categoriaController.text.trim().isEmpty
            ? 'Sin categoría'
            : _categoriaController.text.trim(),
        precio: double.tryParse(_precioController.text) ?? 0.0,
        cantidad: int.tryParse(_cantidadController.text) ?? 0,
        cantidadMinima: int.tryParse(_cantidadMinimaController.text) ?? 0,
        codigoBarras: _codigoBarrasController.text.trim(),
        fechaCreacion: widget.productoInicial?.fechaCreacion ?? ahora,
        fechaActualizacion: ahora,
      );
      widget.onSave(producto);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          TextFormField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre *',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'El nombre es requerido';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descripcionController,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _categoriaController,
            decoration: const InputDecoration(
              labelText: 'Categoría',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _precioController,
            decoration: const InputDecoration(
              labelText: 'Precio',
              border: OutlineInputBorder(),
              prefixText: '\$ ',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final precio = double.tryParse(value);
                if (precio == null || precio < 0) {
                  return 'Ingrese un precio válido';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cantidadController,
            decoration: const InputDecoration(
              labelText: 'Cantidad *',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'La cantidad es requerida';
              }
              final cantidad = int.tryParse(value);
              if (cantidad == null || cantidad < 0) {
                return 'Ingrese una cantidad válida';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cantidadMinimaController,
            decoration: const InputDecoration(
              labelText: 'Cantidad Mínima',
              border: OutlineInputBorder(),
              helperText: 'Alerta cuando el stock esté por debajo de este valor',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final cantidad = int.tryParse(value);
                if (cantidad == null || cantidad < 0) {
                  return 'Ingrese una cantidad válida';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _codigoBarrasController,
            decoration: const InputDecoration(
              labelText: 'Código de Barras',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _guardar,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

