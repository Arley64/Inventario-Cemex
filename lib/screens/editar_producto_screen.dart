import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/product_service.dart';
import '../widgets/product_form.dart';
import '../widgets/cemex_app_bar.dart';

class EditarProductoScreen extends StatelessWidget {
  final Producto producto;
  final ProductService productService;

  const EditarProductoScreen({
    super.key,
    required this.producto,
    required this.productService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CemexAppBar(
        title: 'Editar Producto',
      ),
      body: ProductForm(
        productService: productService,
        productoInicial: producto,
        onSave: (productoActualizado) async {
          try {
            await productService.actualizarProducto(productoActualizado);
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Producto actualizado exitosamente')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error al actualizar producto: $e')),
              );
            }
          }
        },
      ),
    );
  }
}

