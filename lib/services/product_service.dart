import '../models/producto.dart';
import '../models/movimiento_inventario.dart';
import '../repositories/product_repository.dart';
import '../repositories/movimiento_repository.dart';

class ProductService {
  final ProductRepository _productRepository;
  final MovimientoRepository _movimientoRepository;

  ProductService({
    required ProductRepository productRepository,
    required MovimientoRepository movimientoRepository,
  })  : _productRepository = productRepository,
        _movimientoRepository = movimientoRepository;

  Future<List<Producto>> obtenerTodosLosProductos() async {
    return await _productRepository.obtenerTodos();
  }

  Future<Producto?> obtenerProductoPorId(String id) async {
    return await _productRepository.obtenerPorId(id);
  }

  Future<Producto?> obtenerProductoPorCodigo(String codigo) async {
    return await _productRepository.obtenerPorCodigo(codigo);
  }

  Future<void> crearProducto(Producto producto) async {
    await _productRepository.crear(producto);
  }

  Future<void> actualizarProducto(Producto producto) async {
    producto.fechaActualizacion = DateTime.now();
    await _productRepository.actualizar(producto);
  }

  Future<void> eliminarProducto(String id) async {
    await _productRepository.eliminar(id);
  }

  Future<void> ajustarCantidad(
    String productoId,
    int cantidad,
    TipoMovimiento tipo,
    String motivo,
  ) async {
    final producto = await _productRepository.obtenerPorId(productoId);
    if (producto == null) return;

    final movimiento = MovimientoInventario(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productoId: productoId,
      tipo: tipo,
      cantidad: cantidad,
      motivo: motivo,
      fecha: DateTime.now(),
    );

    switch (tipo) {
      case TipoMovimiento.entrada:
        producto.cantidad += cantidad;
        break;
      case TipoMovimiento.salida:
        producto.cantidad = (producto.cantidad - cantidad).clamp(0, double.infinity).toInt();
        break;
      case TipoMovimiento.ajuste:
        producto.cantidad = cantidad;
        break;
    }

    await _productRepository.actualizar(producto);
    await _movimientoRepository.crear(movimiento);
  }

  Future<List<Producto>> buscarProductos(String query) async {
    final productos = await _productRepository.obtenerTodos();
    final queryLower = query.toLowerCase();
    return productos.where((producto) {
      return producto.nombre.toLowerCase().contains(queryLower) ||
          producto.codigoBarras.toLowerCase().contains(queryLower) ||
          producto.descripcion.toLowerCase().contains(queryLower);
    }).toList();
  }

  Future<List<Producto>> obtenerProductosBajoStock() async {
    final productos = await _productRepository.obtenerTodos();
    return productos.where((p) => p.estaBajoStock).toList();
  }
}

