import 'package:hive_flutter/hive_flutter.dart';
import '../models/producto.dart';
import '../models/categoria.dart';
import '../models/movimiento_inventario.dart';
import '../models/estiba_registro.dart';

class HiveService {
  static const String productoBoxName = 'productos';
  static const String categoriaBoxName = 'categorias';
  static const String movimientoBoxName = 'movimientos';
  static const String estibaBoxName = 'estibas';

  static Box<Producto>? _productoBox;
  static Box<Categoria>? _categoriaBox;
  static Box<MovimientoInventario>? _movimientoBox;
  static Box<EstibaRegistro>? _estibaBox;

  static Future<void> init() async {
    // Abrir boxes con tipos específicos usando adaptadores
    _productoBox = await Hive.openBox<Producto>(productoBoxName);
    _categoriaBox = await Hive.openBox<Categoria>(categoriaBoxName);
    _movimientoBox = await Hive.openBox<MovimientoInventario>(movimientoBoxName);
    _estibaBox = await Hive.openBox<EstibaRegistro>(estibaBoxName);
  }

  static Box<Producto> get productoBox {
    if (_productoBox == null) {
      throw Exception('HiveService no inicializado. Llama a HiveService.init() primero.');
    }
    return _productoBox!;
  }

  static Box<Categoria> get categoriaBox {
    if (_categoriaBox == null) {
      throw Exception('HiveService no inicializado. Llama a HiveService.init() primero.');
    }
    return _categoriaBox!;
  }

  static Box<MovimientoInventario> get movimientoBox {
    if (_movimientoBox == null) {
      throw Exception('HiveService no inicializado. Llama a HiveService.init() primero.');
    }
    return _movimientoBox!;
  }

  static Box<EstibaRegistro> get estibaBox {
    if (_estibaBox == null) {
      throw Exception('HiveService no inicializado. Llama a HiveService.init() primero.');
    }
    return _estibaBox!;
  }

  static Future<void> close() async {
    await _productoBox?.close();
    await _categoriaBox?.close();
    await _movimientoBox?.close();
    await _estibaBox?.close();
    await Hive.close();
  }
}

