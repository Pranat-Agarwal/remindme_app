// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inner_exercise.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InnerExerciseAdapter extends TypeAdapter<InnerExercise> {
  @override
  final int typeId = 1;

  @override
  InnerExercise read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InnerExercise(
      name: fields[0] as String,
      reps: fields[1] as String,
      isChecked: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, InnerExercise obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.reps)
      ..writeByte(2)
      ..write(obj.isChecked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InnerExerciseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
