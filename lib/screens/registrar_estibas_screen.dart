import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/estiba_registro.dart';
import '../models/movimiento_inventario.dart';
import '../services/product_service.dart';
import '../services/hive_service.dart';
import '../repositories/estiba_repository.dart';
import '../widgets/cemex_app_bar.dart';

class RegistrarEstibasScreen extends StatefulWidget {
  final Producto producto;
  final ProductService productService;

  const RegistrarEstibasScreen({
    super.key,
    required this.producto,
    required this.productService,
  });

  @override
  State<RegistrarEstibasScreen> createState() => _RegistrarEstibasScreenState();
}

class _RegistrarEstibasScreenState extends State<RegistrarEstibasScreen> {
  final EstibaRepository _estibaRepository = EstibaRepository();
  List<EstibaRegistro> _estibas = [];
  bool _cargando = true;
  final TextEditingController _numeroEstibaController = TextEditingController();
  final TextEditingController _cantidadSacosController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarEstibas();
  }


  @override
  void dispose() {
    _numeroEstibaController.dispose();
    _cantidadSacosController.dispose();
    super.dispose();
  }

  Future<void> _cargarEstibas() async {
    setState(() => _cargando = true);
    try {
      final estibas = await _estibaRepository.obtenerPorProducto(widget.producto.id);
      setState(() {
        _estibas = estibas;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar estibas: $e')),
        );
      }
    }
  }

  Future<void> _agregarEstiba() async {
    final numeroEstibas = int.tryParse(_numeroEstibaController.text);
    final cantidadSacosPorEstiba = int.tryParse(_cantidadSacosController.text);

    if (numeroEstibas == null || numeroEstibas <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese un número de estibas válido')),
      );
      return;
    }

    if (cantidadSacosPorEstiba == null || cantidadSacosPorEstiba <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese una cantidad de sacos válida')),
      );
      return;
    }

    try {
      final estiba = EstibaRegistro(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productoId: widget.producto.id,
        numeroEstiba: numeroEstibas,
        cantidadSacos: cantidadSacosPorEstiba,
        fechaRegistro: DateTime.now(),
      );

      await _estibaRepository.crear(estiba);
      
      // Asegurar que los datos se guarden inmediatamente
      await HiveService.estibaBox.flush();
      
      _numeroEstibaController.clear();
      _cantidadSacosController.clear();
      await _cargarEstibas();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registro guardado: $numeroEstibas estibas × $cantidadSacosPorEstiba sacos = ${numeroEstibas * cantidadSacosPorEstiba} sacos totales'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar estiba: $e')),
        );
      }
    }
  }

  Future<void> _eliminarEstiba(EstibaRegistro estiba) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Estiba'),
        content: Text('¿Estás seguro de eliminar el registro de ${estiba.numeroEstiba} estibas?'),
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
        await _estibaRepository.eliminar(estiba.id);
        // Asegurar que los datos se guarden inmediatamente
        await HiveService.estibaBox.flush();
        await _cargarEstibas();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Estiba eliminada'),
              backgroundColor: Colors.orange,
            ),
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

  int _calcularTotalSacos() {
    return _estibas.fold(0, (sum, estiba) => sum + estiba.totalSacos);
  }

  double _calcularTotalKilogramos() {
    final pesoPorSaco = widget.producto.pesoPorSaco ?? 0.0;
    if (pesoPorSaco <= 0) return 0.0;
    final totalSacos = _calcularTotalSacos();
    return totalSacos * pesoPorSaco;
  }

  double _calcularTotalToneladas() {
    final totalKg = _calcularTotalKilogramos();
    return totalKg / 1000; // Convertir kg a toneladas
  }

  Future<void> _actualizarCantidadProducto() async {
    final totalSacos = _calcularTotalSacos();
    if (totalSacos != widget.producto.cantidad) {
      try {
        await widget.productService.ajustarCantidad(
          widget.producto.id,
          totalSacos,
          TipoMovimiento.ajuste,
          'Actualización desde registro de estibas',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cantidad del producto actualizada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar cantidad: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CemexAppBar(
        title: 'Registrar Estibas',
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Información del producto
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.producto.nombre,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cantidad total en bodega: ${widget.producto.cantidad}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      if ((widget.producto.pesoPorSaco ?? 0) > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Peso por saco: ${widget.producto.pesoPorSaco} kg',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                      if (_estibas.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Total de sacos registrados: ${_calcularTotalSacos()}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        if ((widget.producto.pesoPorSaco ?? 0) > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Total en kilogramos: ${_calcularTotalKilogramos().toStringAsFixed(2)} kg',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Total en toneladas: ${_calcularTotalToneladas().toStringAsFixed(2)} t',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                // Formulario para agregar estiba
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Agregar Nueva Estiba',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _numeroEstibaController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Número de Estibas',
                                hintText: 'Ej: 2',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.numbers),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: _cantidadSacosController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Cantidad de Sacos por Estiba',
                                hintText: 'Ej: 45',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.inventory_2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _agregarEstiba,
                              icon: const Icon(Icons.add),
                              label: const Text('Agregar Estiba'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                          if (_estibas.isNotEmpty) ...[
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _actualizarCantidadProducto,
                              icon: const Icon(Icons.save),
                              label: const Text('Guardar'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Lista de estibas registradas
                Expanded(
                  child: _estibas.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'No hay estibas registradas',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Agrega estibas usando el formulario de arriba',
                                style: TextStyle(fontSize: 14, color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _estibas.length,
                          itemBuilder: (context, index) {
                            final estiba = _estibas[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${estiba.numeroEstiba}',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${estiba.numeroEstiba} estibas × ${estiba.cantidadSacos} sacos',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total: ${estiba.totalSacos} sacos',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    if ((widget.producto.pesoPorSaco ?? 0) > 0) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Peso: ${(estiba.totalSacos * (widget.producto.pesoPorSaco ?? 0)).toStringAsFixed(2)} kg (${(estiba.totalSacos * (widget.producto.pesoPorSaco ?? 0) / 1000).toStringAsFixed(2)} t)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _eliminarEstiba(estiba),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

