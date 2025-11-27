import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/product_service.dart';

class AgregarProductoRapidoScreen extends StatefulWidget {
  final ProductService productService;

  const AgregarProductoRapidoScreen({
    super.key,
    required this.productService,
  });

  @override
  State<AgregarProductoRapidoScreen> createState() =>
      _AgregarProductoRapidoScreenState();
}

class _AgregarProductoRapidoScreenState
    extends State<AgregarProductoRapidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _pesoController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _pesoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _guardando = true);
      try {
        final ahora = DateTime.now();
        final pesoPorSaco = double.tryParse(_pesoController.text);
        if (pesoPorSaco == null || pesoPorSaco <= 0) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('El peso debe ser mayor a 0'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        
        final producto = Producto(
          id: ahora.millisecondsSinceEpoch.toString(),
          nombre: _nombreController.text.trim(),
          descripcion: '',
          categoria: 'Sin categoría',
          precio: 0.0,
          cantidad: 0,
          cantidadMinima: 0,
          codigoBarras: '',
          fechaCreacion: ahora,
          fechaActualizacion: ahora,
          pesoPorSaco: pesoPorSaco,
        );

        await widget.productService.crearProducto(producto);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Producto agregado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al agregar producto: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _guardando = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Producto'),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Producto *',
                  hintText: 'Ingrese el nombre del producto',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2),
                ),
                textCapitalization: TextCapitalization.words,
                autofocus: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pesoController,
                decoration: const InputDecoration(
                  labelText: 'Peso por Saco (kg) *',
                  hintText: 'Ej: 50',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                  helperText: 'Peso en kilogramos por cada saco',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El peso es requerido';
                  }
                  final peso = double.tryParse(value);
                  if (peso == null || peso <= 0) {
                    return 'Ingrese un peso válido mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _guardando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar Producto'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

