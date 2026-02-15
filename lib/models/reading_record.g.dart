// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReadingRecordAdapter extends TypeAdapter<ReadingRecord> {
  @override
  final int typeId = 0;

  @override
  ReadingRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingRecord(
      date: fields[0] as DateTime,
      planDay: fields[1] as int,
      completed: fields[2] as bool,
      completedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ReadingRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.planDay)
      ..writeByte(2)
      ..write(obj.completed)
      ..writeByte(3)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
