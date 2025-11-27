// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estiba_registro.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EstibaRegistroAdapter extends TypeAdapter<EstibaRegistro> {
  @override
  final int typeId = 4;

  @override
  EstibaRegistro read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EstibaRegistro(
      id: fields[0] as String,
      productoId: fields[1] as String,
      numeroEstiba: fields[2] as int,
      cantidadSacos: fields[3] as int,
      fechaRegistro: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, EstibaRegistro obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productoId)
      ..writeByte(2)
      ..write(obj.numeroEstiba)
      ..writeByte(3)
      ..write(obj.cantidadSacos)
      ..writeByte(4)
      ..write(obj.fechaRegistro);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EstibaRegistroAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
