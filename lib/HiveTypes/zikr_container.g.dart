// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zikr_container.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ZikrContainerAdapter extends TypeAdapter<ZikrContainer> {
  @override
  final int typeId = 1;

  @override
  ZikrContainer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ZikrContainer(
      zikrText: fields[0] as String,
      maxCount: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ZikrContainer obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.zikrText)
      ..writeByte(1)
      ..write(obj.maxCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZikrContainerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
