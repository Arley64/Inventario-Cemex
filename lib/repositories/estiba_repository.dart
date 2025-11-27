import '../models/estiba_registro.dart';
import '../services/hive_service.dart';

class EstibaRepository {
  Future<List<EstibaRegistro>> obtenerTodos() async {
    return HiveService.estibaBox.values.toList();
  }

  Future<List<EstibaRegistro>> obtenerPorProducto(String productoId) async {
    final estibas = await obtenerTodos();
    return estibas.where((e) => e.productoId == productoId).toList();
  }

  Future<EstibaRegistro?> obtenerPorId(String id) async {
    return HiveService.estibaBox.get(id);
  }

  Future<void> crear(EstibaRegistro estiba) async {
    await HiveService.estibaBox.put(estiba.id, estiba);
  }

  Future<void> eliminar(String id) async {
    await HiveService.estibaBox.delete(id);
  }

  Future<void> eliminarPorProducto(String productoId) async {
    final estibas = await obtenerPorProducto(productoId);
    for (var estiba in estibas) {
      await eliminar(estiba.id);
    }
  }
}

