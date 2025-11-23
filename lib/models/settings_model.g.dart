// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 2;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      cycleResetDay: fields[0] as int,
      dailyLimitBytes: fields[1] as int?,
      showNotificationWhenDisconnected: fields[2] as bool,
      startServiceOnBoot: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.cycleResetDay)
      ..writeByte(1)
      ..write(obj.dailyLimitBytes)
      ..writeByte(2)
      ..write(obj.showNotificationWhenDisconnected)
      ..writeByte(3)
      ..write(obj.startServiceOnBoot);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
