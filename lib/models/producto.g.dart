// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'producto.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductoAdapter extends TypeAdapter<Producto> {
  @override
  final int typeId = 0;

  @override
  Producto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Producto(
      id: fields[0] as String,
      nombre: fields[1] as String,
      descripcion: fields[2] as String,
      categoria: fields[3] as String,
      precio: fields[4] as double,
      cantidad: fields[5] as int,
      cantidadMinima: fields[6] as int,
      codigoBarras: fields[7] as String,
      fechaCreacion: fields[8] as DateTime,
      fechaActualizacion: fields[9] as DateTime,
      pesoPorSaco: fields[10] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Producto obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nombre)
      ..writeByte(2)
      ..write(obj.descripcion)
      ..writeByte(3)
      ..write(obj.categoria)
      ..writeByte(4)
      ..write(obj.precio)
      ..writeByte(5)
      ..write(obj.cantidad)
      ..writeByte(6)
      ..write(obj.cantidadMinima)
      ..writeByte(7)
      ..write(obj.codigoBarras)
      ..writeByte(8)
      ..write(obj.fechaCreacion)
      ..writeByte(9)
      ..write(obj.fechaActualizacion)
      ..writeByte(10)
      ..write(obj.pesoPorSaco);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
