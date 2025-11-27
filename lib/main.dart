import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/producto.dart';
import 'models/categoria.dart';
import 'models/movimiento_inventario.dart';
import 'models/estiba_registro.dart';
import 'services/hive_service.dart';
import 'services/product_service.dart';
import 'repositories/product_repository.dart';
import 'repositories/movimiento_repository.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Inicializar Hive
    await Hive.initFlutter();
    
    // Registrar adaptadores
    Hive.registerAdapter(ProductoAdapter());
    Hive.registerAdapter(CategoriaAdapter());
    Hive.registerAdapter(MovimientoInventarioAdapter());
    Hive.registerAdapter(TipoMovimientoAdapter());
    Hive.registerAdapter(EstibaRegistroAdapter());
    
    // Inicializar servicio de Hive
    await HiveService.init();
  } catch (e) {
    debugPrint('Error al inicializar Hive: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario CEMEX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE31837), // Color rojo de CEMEX
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

