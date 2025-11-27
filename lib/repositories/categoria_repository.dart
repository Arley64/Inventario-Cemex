import '../models/categoria.dart';
import '../services/hive_service.dart';

class CategoriaRepository {
  Future<List<Categoria>> obtenerTodas() async {
    return HiveService.categoriaBox.values.toList();
  }

  Future<Categoria?> obtenerPorId(String id) async {
    return HiveService.categoriaBox.get(id);
  }

  Future<void> crear(Categoria categoria) async {
    await HiveService.categoriaBox.put(categoria.id, categoria);
  }

  Future<void> actualizar(Categoria categoria) async {
    await HiveService.categoriaBox.put(categoria.id, categoria);
  }

  Future<void> eliminar(String id) async {
    await HiveService.categoriaBox.delete(id);
  }
}

