import '../models/producto.dart';
import '../services/hive_service.dart';

class ProductRepository {
  Future<List<Producto>> obtenerTodos() async {
    return HiveService.productoBox.values.toList();
  }

  Future<Producto?> obtenerPorId(String id) async {
    return HiveService.productoBox.get(id);
  }

  Future<Producto?> obtenerPorCodigo(String codigo) async {
    final productos = await obtenerTodos();
    try {
      return productos.firstWhere(
        (p) => p.codigoBarras == codigo,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> crear(Producto producto) async {
    await HiveService.productoBox.put(producto.id, producto);
  }

  Future<void> actualizar(Producto producto) async {
    await HiveService.productoBox.put(producto.id, producto);
  }

  Future<void> eliminar(String id) async {
    await HiveService.productoBox.delete(id);
  }

  Future<int> contar() async {
    return HiveService.productoBox.length;
  }
}

