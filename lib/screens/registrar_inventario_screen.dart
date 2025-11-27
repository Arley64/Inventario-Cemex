import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/movimiento_inventario.dart';
import '../services/product_service.dart';
import '../widgets/cemex_app_bar.dart';
import 'registrar_estibas_screen.dart';

class RegistrarInventarioScreen extends StatefulWidget {
  final ProductService productService;

  const RegistrarInventarioScreen({
    super.key,
    required this.productService,
  });

  @override
  State<RegistrarInventarioScreen> createState() =>
      _RegistrarInventarioScreenState();
}

class _RegistrarInventarioScreenState extends State<RegistrarInventarioScreen> {
  List<Producto> _productos = [];
  Map<String, int> _cantidades = {};
  bool _cargando = true;
  bool _guardando = false;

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
        // Inicializar cantidades con los valores actuales
        for (var producto in productos) {
          _cantidades[producto.id] = producto.cantidad;
        }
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

  Future<void> _abrirPantallaEstibas(Producto producto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RegistrarEstibasScreen(
          producto: producto,
          productService: widget.productService,
        ),
      ),
    );
    // Recargar productos para actualizar las cantidades
    _cargarProductos();
  }

  Future<void> _guardarInventario() async {
    if (_productos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay productos para registrar')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      for (var producto in _productos) {
        final nuevaCantidad = _cantidades[producto.id] ?? 0;
        if (nuevaCantidad != producto.cantidad) {
          await widget.productService.ajustarCantidad(
            producto.id,
            nuevaCantidad,
            TipoMovimiento.ajuste,
            'Registro de inventario actual',
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventario registrado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar inventario: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CemexAppBar(
        title: 'Registrar Inventario',
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No hay productos registrados',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Agrega productos primero para registrar el inventario',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16.0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.2,
                        ),
                        itemCount: _productos.length,
                        itemBuilder: (context, index) {
                          final producto = _productos[index];
                          final cantidadRegistrada = _cantidades[producto.id] ?? producto.cantidad;
                          final tieneCantidadRegistrada = _cantidades.containsKey(producto.id) &&
                              _cantidades[producto.id] != producto.cantidad;
                          
                          return ElevatedButton(
                            onPressed: () => _abrirPantallaEstibas(producto),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                              elevation: 4,
                              padding: const EdgeInsets.all(16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: tieneCantidadRegistrada
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.grey.shade300,
                                  width: tieneCantidadRegistrada ? 3 : 1,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.inventory_2,
                                    size: 32,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  producto.nombre,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Actual: ${producto.cantidad}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                if (tieneCantidadRegistrada)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Nueva: $cantidadRegistrada',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _guardando ? null : _guardarInventario,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Theme.of(context).colorScheme.primary,
                          ),
                          child: _guardando
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Guardar Inventario',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
