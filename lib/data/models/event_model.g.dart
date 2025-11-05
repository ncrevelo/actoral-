// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 5;

  @override
  EventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      type: fields[3] as EventType,
      dateTime: fields[4] as DateTime,
      location: fields[5] as String?,
      scriptId: fields[6] as String?,
      characterId: fields[7] as String?,
      hasReminder: fields[8] as bool,
      reminderTime: fields[9] as DateTime?,
      notes: fields[10] as String?,
      createdAt: fields[11] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.dateTime)
      ..writeByte(5)
      ..write(obj.location)
      ..writeByte(6)
      ..write(obj.scriptId)
      ..writeByte(7)
      ..write(obj.characterId)
      ..writeByte(8)
      ..write(obj.hasReminder)
      ..writeByte(9)
      ..write(obj.reminderTime)
      ..writeByte(10)
      ..write(obj.notes)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EventTypeAdapterAdapter extends TypeAdapter<EventTypeAdapter> {
  @override
  final int typeId = 6;

  @override
  EventTypeAdapter read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return EventTypeAdapter.audition;
      case 1:
        return EventTypeAdapter.rehearsal;
      case 2:
        return EventTypeAdapter.performance;
      case 3:
        return EventTypeAdapter.callback;
      case 4:
        return EventTypeAdapter.other;
      default:
        return EventTypeAdapter.audition;
    }
  }

  @override
  void write(BinaryWriter writer, EventTypeAdapter obj) {
    switch (obj) {
      case EventTypeAdapter.audition:
        writer.writeByte(0);
        break;
      case EventTypeAdapter.rehearsal:
        writer.writeByte(1);
        break;
      case EventTypeAdapter.performance:
        writer.writeByte(2);
        break;
      case EventTypeAdapter.callback:
        writer.writeByte(3);
        break;
      case EventTypeAdapter.other:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventTypeAdapterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
