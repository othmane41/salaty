// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rakaat_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RakaatSessionAdapter extends TypeAdapter<RakaatSession> {
  @override
  final int typeId = 0;

  @override
  RakaatSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RakaatSession(
      id: fields[0] as String,
      prayerName: fields[1] as String,
      rakaatCount: fields[2] as int,
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, RakaatSession obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.prayerName)
      ..writeByte(2)
      ..write(obj.rakaatCount)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RakaatSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
