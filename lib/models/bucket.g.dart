// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bucket.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BucketAdapter extends TypeAdapter<Bucket> {
  @override
  final int typeId = 0;

  @override
  Bucket read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Bucket(
      cycleDay: fields[0] as int,
      dateStart: fields[1] as DateTime,
      rxBytes: fields[2] as int,
      txBytes: fields[3] as int,
      totalBytes: fields[4] as int,
      peakHourBytes: fields[5] as int?,
      updatedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Bucket obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.cycleDay)
      ..writeByte(1)
      ..write(obj.dateStart)
      ..writeByte(2)
      ..write(obj.rxBytes)
      ..writeByte(3)
      ..write(obj.txBytes)
      ..writeByte(4)
      ..write(obj.totalBytes)
      ..writeByte(5)
      ..write(obj.peakHourBytes)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BucketAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
