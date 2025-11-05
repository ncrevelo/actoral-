import 'package:hive/hive.dart';
import '../../domain/entities/event.dart';

part 'event_model.g.dart';

@HiveType(typeId: 5)
class EventModel extends Event {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String title;

  @HiveField(2)
  @override
  final String? description;

  @HiveField(3)
  @override
  final EventType type;

  @HiveField(4)
  @override
  final DateTime dateTime;

  @HiveField(5)
  @override
  final String? location;

  @HiveField(6)
  @override
  final String? scriptId;

  @HiveField(7)
  @override
  final String? characterId;

  @HiveField(8)
  @override
  final bool hasReminder;

  @HiveField(9)
  @override
  final DateTime? reminderTime;

  @HiveField(10)
  @override
  final String? notes;

  @HiveField(11)
  @override
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    required this.dateTime,
    this.location,
    this.scriptId,
    this.characterId,
    this.hasReminder = false,
    this.reminderTime,
    this.notes,
    required this.createdAt,
  }) : super(
          id: id,
          title: title,
          description: description,
          type: type,
          dateTime: dateTime,
          location: location,
          scriptId: scriptId,
          characterId: characterId,
          hasReminder: hasReminder,
          reminderTime: reminderTime,
          notes: notes,
          createdAt: createdAt,
        );

  factory EventModel.fromEntity(Event event) {
    return EventModel(
      id: event.id,
      title: event.title,
      description: event.description,
      type: event.type,
      dateTime: event.dateTime,
      location: event.location,
      scriptId: event.scriptId,
      characterId: event.characterId,
      hasReminder: event.hasReminder,
      reminderTime: event.reminderTime,
      notes: event.notes,
      createdAt: event.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'date_time': dateTime.toIso8601String(),
      'location': location,
      'script_id': scriptId,
      'character_id': characterId,
      'has_reminder': hasReminder,
      'reminder_time': reminderTime?.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      type: EventType.values.firstWhere((e) => e.name == (json['type'] as String)),
      dateTime: DateTime.parse(json['date_time'] as String),
      location: json['location'] as String?,
      scriptId: json['script_id'] as String?,
      characterId: json['character_id'] as String?,
      hasReminder: (json['has_reminder'] as bool?) ?? false,
      reminderTime: json['reminder_time'] != null
          ? DateTime.parse(json['reminder_time'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

// Adapter for EventType enum
@HiveType(typeId: 6)
enum EventTypeAdapter {
  @HiveField(0)
  audition,
  @HiveField(1)
  rehearsal,
  @HiveField(2)
  performance,
  @HiveField(3)
  callback,
  @HiveField(4)
  other,
}
