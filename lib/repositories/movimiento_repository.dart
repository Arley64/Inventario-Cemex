import '../models/movimiento_inventario.dart';
import '../services/hive_service.dart';

class MovimientoRepository {
  Future<List<MovimientoInventario>> obtenerTodos() async {
    return HiveService.movimientoBox.values.toList();
  }

  Future<List<MovimientoInventario>> obtenerPorProducto(String productoId) async {
    final movimientos = await obtenerTodos();
    return movimientos.where((m) => m.productoId == productoId).toList();
  }

  Future<MovimientoInventario?> obtenerPorId(String id) async {
    return HiveService.movimientoBox.get(id);
  }

  Future<void> crear(MovimientoInventario movimiento) async {
    await HiveService.movimientoBox.put(movimiento.id, movimiento);
  }

  Future<void> eliminar(String id) async {
    await HiveService.movimientoBox.delete(id);
  }
}

