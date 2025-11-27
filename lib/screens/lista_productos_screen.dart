import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../widgets/cemex_app_bar.dart';
import '../widgets/expandable_fab.dart';
import 'agregar_producto_screen.dart';
import 'agregar_producto_rapido_screen.dart';
import 'detalle_producto_screen.dart';
import 'inventarios_realizados_screen.dart';
import 'registrar_inventario_screen.dart';

class ListaProductosScreen extends StatefulWidget {
  final ProductService productService;

  const ListaProductosScreen({
    super.key,
    required this.productService,
  });

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  List<Producto> _productos = [];
  List<Producto> _productosFiltrados = [];
  bool _cargando = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargando = true);
    try {
      final productos = await widget.productService.obtenerTodosLosProductos();
      setState(() {
        _productos = productos;
        _productosFiltrados = productos;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar productos: $e')),
        );
      }
    }
  }

  void _filtrarProductos(String query) {
    setState(() {
      if (query.isEmpty) {
        _productosFiltrados = _productos;
      } else {
        _productosFiltrados = _productos.where((producto) {
          return producto.nombre.toLowerCase().contains(query.toLowerCase()) ||
              producto.codigoBarras.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Producto'),
        content: Text('¿Estás seguro de eliminar ${producto.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await widget.productService.eliminarProducto(producto.id);
        _cargarProductos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Producto eliminado')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al eliminar: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CemexAppBar(
        title: 'Inventario',
        additionalActions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarProductos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar producto',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filtrarProductos,
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _productosFiltrados.isEmpty
                    ? const Center(
                        child: Text('No hay productos registrados'),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarProductos,
                        child: ListView.builder(
                          itemCount: _productosFiltrados.length,
                          itemBuilder: (context, index) {
                            final producto = _productosFiltrados[index];
                            return ProductCard(
                              producto: producto,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetalleProductoScreen(
                                      producto: producto,
                                      productService: widget.productService,
                                    ),
                                  ),
                                );
                                _cargarProductos();
                              },
                              onDelete: () => _eliminarProducto(producto),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: ExpandableFAB(
        onAgregarProducto: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AgregarProductoRapidoScreen(
                productService: widget.productService,
              ),
            ),
          );
          _cargarProductos();
        },
        onVerInventarios: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventariosRealizadosScreen(
                productService: widget.productService,
              ),
            ),
          );
        },
        onRegistrarInventario: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RegistrarInventarioScreen(
                productService: widget.productService,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

