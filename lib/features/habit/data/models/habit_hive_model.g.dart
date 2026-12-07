// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitHiveModelAdapter extends TypeAdapter<HabitHiveModel> {
  @override
  final int typeId = 1;

  @override
  HabitHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitHiveModel(
      name: fields[0] as String,
      description: fields[1] as String,
      colorSelected: fields[2] as int,
      iconSelected: fields[3] as int,
      goalPerWeek: fields[4] as int,
      completedDates: (fields[5] as List).cast<DateTime>(),
    );
  }

  @override
  void write(BinaryWriter writer, HabitHiveModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.colorSelected)
      ..writeByte(3)
      ..write(obj.iconSelected)
      ..writeByte(4)
      ..write(obj.goalPerWeek)
      ..writeByte(5)
      ..write(obj.completedDates);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
