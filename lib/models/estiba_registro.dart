import 'package:hive/hive.dart';

part 'estiba_registro.g.dart';

@HiveType(typeId: 4)
class EstibaRegistro extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String productoId;

  @HiveField(2)
  int numeroEstiba;

  @HiveField(3)
  int cantidadSacos;

  @HiveField(4)
  DateTime fechaRegistro;

  EstibaRegistro({
    required this.id,
    required this.productoId,
    required this.numeroEstiba,
    required this.cantidadSacos,
    required this.fechaRegistro,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productoId': productoId,
      'numeroEstiba': numeroEstiba,
      'cantidadSacos': cantidadSacos,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  factory EstibaRegistro.fromMap(Map<String, dynamic> map) {
    return EstibaRegistro(
      id: map['id'] ?? '',
      productoId: map['productoId'] ?? '',
      numeroEstiba: map['numeroEstiba'] ?? 0,
      cantidadSacos: map['cantidadSacos'] ?? 0,
      fechaRegistro: DateTime.parse(map['fechaRegistro']),
    );
  }

  String get formato => '$numeroEstiba-$cantidadSacos';
  
  int get totalSacos => numeroEstiba * cantidadSacos;
}

