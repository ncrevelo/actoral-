import 'package:equatable/equatable.dart';

/// Tipo de evento
enum EventType {
  audition,
  rehearsal,
  performance,
  callback,
  other,
}

/// Entidad de Evento (Audición/Ensayo)
class Event extends Equatable {
  final String id;
  final String title;
  final String? description;
  final EventType type;
  final DateTime dateTime;
  final String? location;
  final String? scriptId; // Guión relacionado
  final String? characterId; // Personaje relacionado
  final bool hasReminder;
  final DateTime? reminderTime;
  final String? notes;
  final DateTime createdAt;

  const Event({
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
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        type,
        dateTime,
        location,
        scriptId,
        characterId,
        hasReminder,
        reminderTime,
        notes,
        createdAt,
      ];
}
