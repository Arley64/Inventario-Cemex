import 'package:flutter/material.dart';
import 'dart:async';
import '../services/product_service.dart';
import '../repositories/product_repository.dart';
import '../repositories/movimiento_repository.dart';
import 'lista_productos_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navegarAHome();
  }

  Future<void> _navegarAHome() async {
    // Esperar 2 segundos para mostrar el logo
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

    // Inicializar servicios
    final productRepository = ProductRepository();
    final movimientoRepository = MovimientoRepository();
    final productService = ProductService(
      productRepository: productRepository,
      movimientoRepository: movimientoRepository,
    );

    // Navegar a la pantalla principal
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ListaProductosScreen(
          productService: productService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de CEMEX
              Image.asset(
                'lib/img/cemex-logo-2023-removebg-preview.png',
                width: 250,
                height: 250,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.business,
                          size: 100,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'CEMEX',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
              // Indicador de carga
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE31837)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

