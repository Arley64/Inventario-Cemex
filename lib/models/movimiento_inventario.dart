import 'package:hive/hive.dart';

part 'movimiento_inventario.g.dart';

@HiveType(typeId: 3)
enum TipoMovimiento {
  @HiveField(0)
  entrada,
  @HiveField(1)
  salida,
  @HiveField(2)
  ajuste,
}

@HiveType(typeId: 2)
class MovimientoInventario extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String productoId;

  @HiveField(2)
  TipoMovimiento tipo;

  @HiveField(3)
  int cantidad;

  @HiveField(4)
  String motivo;

  @HiveField(5)
  DateTime fecha;

  @HiveField(6)
  String usuario;

  MovimientoInventario({
    required this.id,
    required this.productoId,
    required this.tipo,
    required this.cantidad,
    this.motivo = '',
    required this.fecha,
    this.usuario = 'Usuario',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productoId': productoId,
      'tipo': tipo.toString(),
      'cantidad': cantidad,
      'motivo': motivo,
      'fecha': fecha.toIso8601String(),
      'usuario': usuario,
    };
  }

  factory MovimientoInventario.fromMap(Map<String, dynamic> map) {
    return MovimientoInventario(
      id: map['id'] ?? '',
      productoId: map['productoId'] ?? '',
      tipo: TipoMovimiento.values.firstWhere(
        (e) => e.toString() == map['tipo'],
        orElse: () => TipoMovimiento.ajuste,
      ),
      cantidad: map['cantidad'] ?? 0,
      motivo: map['motivo'] ?? '',
      fecha: DateTime.parse(map['fecha']),
      usuario: map['usuario'] ?? 'Usuario',
    );
  }
}

