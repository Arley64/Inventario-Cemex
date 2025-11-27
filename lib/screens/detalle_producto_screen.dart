import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/movimiento_inventario.dart';
import '../services/product_service.dart';
import '../widgets/cemex_app_bar.dart';
import 'editar_producto_screen.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;
  final ProductService productService;

  const DetalleProductoScreen({
    super.key,
    required this.producto,
    required this.productService,
  });

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  late Producto _producto;

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
    _cargarProducto();
  }

  Future<void> _cargarProducto() async {
    final producto = await widget.productService.obtenerProductoPorId(_producto.id);
    if (producto != null && mounted) {
      setState(() => _producto = producto);
    }
  }

  Future<void> _mostrarDialogoAjuste() async {
    final cantidadController = TextEditingController();
    final motivoController = TextEditingController();
    TipoMovimiento tipoSeleccionado = TipoMovimiento.ajuste;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ajustar Inventario'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<TipoMovimiento>(
                value: tipoSeleccionado,
                decoration: const InputDecoration(labelText: 'Tipo de movimiento'),
                items: TipoMovimiento.values.map((tipo) {
                  return DropdownMenuItem(
                    value: tipo,
                    child: Text(tipo.toString().split('.').last),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => tipoSeleccionado = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cantidadController,
                decoration: const InputDecoration(labelText: 'Cantidad'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: motivoController,
                decoration: const InputDecoration(labelText: 'Motivo'),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                final cantidad = int.tryParse(cantidadController.text);
                if (cantidad != null && cantidad > 0) {
                  Navigator.pop(context);
                  _ajustarCantidad(
                    tipoSeleccionado,
                    cantidad,
                    motivoController.text,
                  );
                }
              },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ajustarCantidad(
    TipoMovimiento tipo,
    int cantidad,
    String motivo,
  ) async {
    try {
      await widget.productService.ajustarCantidad(
        _producto.id,
        cantidad,
        tipo,
        motivo,
      );
      _cargarProducto();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inventario ajustado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CemexAppBar(
        title: _producto.nombre,
        additionalActions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditarProductoScreen(
                    producto: _producto,
                    productService: widget.productService,
                  ),
                ),
              );
              _cargarProducto();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _producto.nombre,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    if (_producto.descripcion.isNotEmpty)
                      Text(
                        _producto.descripcion,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    const Divider(),
                    _InfoRow(label: 'Categoría', value: _producto.categoria),
                    _InfoRow(
                      label: 'Cantidad',
                      value: '${_producto.cantidad}',
                      highlight: _producto.estaBajoStock,
                    ),
                    _InfoRow(
                      label: 'Cantidad Mínima',
                      value: '${_producto.cantidadMinima}',
                    ),
                    _InfoRow(
                      label: 'Precio',
                      value: '\$${_producto.precio.toStringAsFixed(2)}',
                    ),
                    if (_producto.codigoBarras.isNotEmpty)
                      _InfoRow(
                        label: 'Código de Barras',
                        value: _producto.codigoBarras,
                      ),
                    if (_producto.estaBajoStock)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.orange.shade700),
                            const SizedBox(width: 8),
                            Text(
                              'Stock bajo',
                              style: TextStyle(color: Colors.orange.shade700),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _mostrarDialogoAjuste,
                    icon: const Icon(Icons.inventory_2),
                    label: const Text('Ajustar Inventario'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: highlight ? Colors.orange : null,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: highlight ? Colors.orange : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

