import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../widgets/cemex_app_bar.dart';

class InventariosRealizadosScreen extends StatefulWidget {
  final ProductService productService;

  const InventariosRealizadosScreen({
    super.key,
    required this.productService,
  });

  @override
  State<InventariosRealizadosScreen> createState() =>
      _InventariosRealizadosScreenState();
}

class _InventariosRealizadosScreenState
    extends State<InventariosRealizadosScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CemexAppBar(
        title: 'Inventarios Realizados',
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Inventarios Realizados',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Aquí se mostrarán los inventarios realizados anteriormente',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

