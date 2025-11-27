import 'package:hive/hive.dart';

part 'categoria.g.dart';

@HiveType(typeId: 1)
class Categoria extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String nombre;

  @HiveField(2)
  String descripcion;

  @HiveField(3)
  String color;

  Categoria({
    required this.id,
    required this.nombre,
    this.descripcion = '',
    this.color = '#2196F3',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'color': color,
    };
  }

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      color: map['color'] ?? '#2196F3',
    );
  }
}

