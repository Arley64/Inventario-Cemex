// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movimiento_inventario.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MovimientoInventarioAdapter extends TypeAdapter<MovimientoInventario> {
  @override
  final int typeId = 2;

  @override
  MovimientoInventario read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MovimientoInventario(
      id: fields[0] as String,
      productoId: fields[1] as String,
      tipo: fields[2] as TipoMovimiento,
      cantidad: fields[3] as int,
      motivo: fields[4] as String,
      fecha: fields[5] as DateTime,
      usuario: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MovimientoInventario obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productoId)
      ..writeByte(2)
      ..write(obj.tipo)
      ..writeByte(3)
      ..write(obj.cantidad)
      ..writeByte(4)
      ..write(obj.motivo)
      ..writeByte(5)
      ..write(obj.fecha)
      ..writeByte(6)
      ..write(obj.usuario);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovimientoInventarioAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TipoMovimientoAdapter extends TypeAdapter<TipoMovimiento> {
  @override
  final int typeId = 3;

  @override
  TipoMovimiento read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TipoMovimiento.entrada;
      case 1:
        return TipoMovimiento.salida;
      case 2:
        return TipoMovimiento.ajuste;
      default:
        return TipoMovimiento.entrada;
    }
  }

  @override
  void write(BinaryWriter writer, TipoMovimiento obj) {
    switch (obj) {
      case TipoMovimiento.entrada:
        writer.writeByte(0);
        break;
      case TipoMovimiento.salida:
        writer.writeByte(1);
        break;
      case TipoMovimiento.ajuste:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoMovimientoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
