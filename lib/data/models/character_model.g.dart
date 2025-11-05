// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CharacterModelAdapter extends TypeAdapter<CharacterModel> {
  @override
  final int typeId = 3;

  @override
  CharacterModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CharacterModel(
      id: fields[0] as String,
      name: fields[1] as String,
      scriptId: fields[2] as String?,
      scriptTitle: fields[3] as String?,
      description: fields[4] as String,
      role: fields[5] as String,
      traits: (fields[6] as List).cast<String>(),
      emotionalRange: fields[7] as String,
      notes: (fields[8] as List).cast<String>(),
      imagePaths: (fields[9] as List).cast<String>(),
      createdAt: fields[10] as DateTime,
      updatedAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CharacterModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.scriptId)
      ..writeByte(3)
      ..write(obj.scriptTitle)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.role)
      ..writeByte(6)
      ..write(obj.traits)
      ..writeByte(7)
      ..write(obj.emotionalRange)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.imagePaths)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
