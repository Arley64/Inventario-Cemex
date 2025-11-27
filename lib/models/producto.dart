import 'package:hive/hive.dart';

part 'producto.g.dart';

@HiveType(typeId: 0)
class Producto extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String nombre;

  @HiveField(2)
  String descripcion;

  @HiveField(3)
  String categoria;

  @HiveField(4)
  double precio;

  @HiveField(5)
  int cantidad;

  @HiveField(6)
  int cantidadMinima;

  @HiveField(7)
  String codigoBarras;

  @HiveField(8)
  DateTime fechaCreacion;

  @HiveField(9)
  DateTime fechaActualizacion;

  @HiveField(10)
  double? pesoPorSaco; // Peso en kilogramos por saco (nullable para compatibilidad)

  Producto({
    required this.id,
    required this.nombre,
    this.descripcion = '',
    this.categoria = 'Sin categoría',
    this.precio = 0.0,
    this.cantidad = 0,
    this.cantidadMinima = 0,
    this.codigoBarras = '',
    required this.fechaCreacion,
    required this.fechaActualizacion,
    this.pesoPorSaco,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'precio': precio,
      'cantidad': cantidad,
      'cantidadMinima': cantidadMinima,
      'codigoBarras': codigoBarras,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
      'pesoPorSaco': pesoPorSaco,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      categoria: map['categoria'] ?? 'Sin categoría',
      precio: (map['precio'] ?? 0.0).toDouble(),
      cantidad: map['cantidad'] ?? 0,
      cantidadMinima: map['cantidadMinima'] ?? 0,
      codigoBarras: map['codigoBarras'] ?? '',
      fechaCreacion: DateTime.parse(map['fechaCreacion']),
      fechaActualizacion: DateTime.parse(map['fechaActualizacion']),
      pesoPorSaco: map['pesoPorSaco'] != null ? (map['pesoPorSaco'] as num).toDouble() : null,
    );
  }

  bool get estaBajoStock => cantidad <= cantidadMinima;
}

