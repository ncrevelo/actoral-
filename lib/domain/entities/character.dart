import 'package:equatable/equatable.dart';

/// Entidad de Personaje
class Character extends Equatable {
  final String id;
  final String name;
  final String? scriptId; // Guión asociado
  final String? scriptTitle;
  final String description;
  final String role;
  final List<String> traits;
  final String emotionalRange;
  final List<String> notes; // Notas del actor
  final List<String> imagePaths; // Galería de referencias
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Character({
    required this.id,
    required this.name,
    this.scriptId,
    this.scriptTitle,
    required this.description,
    required this.role,
    required this.traits,
    required this.emotionalRange,
    required this.notes,
    required this.imagePaths,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        scriptId,
        scriptTitle,
        description,
        role,
        traits,
        emotionalRange,
        notes,
        imagePaths,
        createdAt,
        updatedAt,
      ];
}
