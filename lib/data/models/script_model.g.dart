// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'script_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ScriptModelAdapter extends TypeAdapter<ScriptModel> {
  @override
  final int typeId = 0;

  @override
  ScriptModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScriptModel(
      id: fields[0] as String,
      title: fields[1] as String,
      author: fields[2] as String?,
      filePath: fields[3] as String,
      content: fields[4] as String?,
      createdAt: fields[5] as DateTime,
      analyzedAt: fields[6] as DateTime?,
      analysis: fields[7] as ScriptAnalysisModel?,
    );
  }

  @override
  void write(BinaryWriter writer, ScriptModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.author)
      ..writeByte(3)
      ..write(obj.filePath)
      ..writeByte(4)
      ..write(obj.content)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.analyzedAt)
      ..writeByte(7)
      ..write(obj.analysis);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScriptModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ScriptAnalysisModelAdapter extends TypeAdapter<ScriptAnalysisModel> {
  @override
  final int typeId = 1;

  @override
  ScriptAnalysisModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScriptAnalysisModel(
      summary: fields[0] as String,
      characters: (fields[1] as List).cast<CharacterInfoModel>(),
      genre: fields[2] as String,
      tone: fields[3] as String,
      themes: (fields[4] as List).cast<String>(),
      insights: (fields[5] as Map).cast<String, String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ScriptAnalysisModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.summary)
      ..writeByte(1)
      ..write(obj.characters)
      ..writeByte(2)
      ..write(obj.genre)
      ..writeByte(3)
      ..write(obj.tone)
      ..writeByte(4)
      ..write(obj.themes)
      ..writeByte(5)
      ..write(obj.insights);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScriptAnalysisModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CharacterInfoModelAdapter extends TypeAdapter<CharacterInfoModel> {
  @override
  final int typeId = 2;

  @override
  CharacterInfoModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CharacterInfoModel(
      name: fields[0] as String,
      description: fields[1] as String,
      role: fields[2] as String,
      traits: (fields[3] as List).cast<String>(),
      arc: fields[4] as String,
      keyDialogues: (fields[5] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, CharacterInfoModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.role)
      ..writeByte(3)
      ..write(obj.traits)
      ..writeByte(4)
      ..write(obj.arc)
      ..writeByte(5)
      ..write(obj.keyDialogues);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterInfoModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
