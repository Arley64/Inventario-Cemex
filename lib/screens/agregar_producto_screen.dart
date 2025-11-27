import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/product_service.dart';
import '../widgets/product_form.dart';
import '../widgets/cemex_app_bar.dart';

class AgregarProductoScreen extends StatelessWidget {
  final ProductService productService;

  const AgregarProductoScreen({
    super.key,
    required this.productService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CemexAppBar(
        title: 'Agregar Producto',
      ),
      body: ProductForm(
        productService: productService,
        onSave: (producto) async {
          try {
            await productService.crearProducto(producto);
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Producto agregado exitosamente')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error al agregar producto: $e')),
              );
            }
          }
        },
      ),
    );
  }
}

