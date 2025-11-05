import 'package:equatable/equatable.dart';

/// Entidad de Guión
class Script extends Equatable {
  final String id;
  final String title;
  final String? author;
  final String filePath;
  final String? content;
  final DateTime createdAt;
  final DateTime? analyzedAt;
  final ScriptAnalysis? analysis;

  const Script({
    required this.id,
    required this.title,
    this.author,
    required this.filePath,
    this.content,
    required this.createdAt,
    this.analyzedAt,
    this.analysis,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        author,
        filePath,
        content,
        createdAt,
        analyzedAt,
        analysis,
      ];
}

/// Análisis del guión generado por IA
class ScriptAnalysis extends Equatable {
  final String summary;
  final List<CharacterInfo> characters;
  final String genre;
  final String tone;
  final List<String> themes;
  final Map<String, String> insights; // Key insights del guión

  const ScriptAnalysis({
    required this.summary,
    required this.characters,
    required this.genre,
    required this.tone,
    required this.themes,
    required this.insights,
  });

  @override
  List<Object?> get props => [
        summary,
        characters,
        genre,
        tone,
        themes,
        insights,
      ];
}

/// Información de un personaje dentro del análisis
class CharacterInfo extends Equatable {
  final String name;
  final String description;
  final String role; // Protagonista, Antagonista, etc.
  final List<String> traits; // Características
  final String arc; // Arco dramático
  final List<String> keyDialogues; // Diálogos importantes

  const CharacterInfo({
    required this.name,
    required this.description,
    required this.role,
    required this.traits,
    required this.arc,
    required this.keyDialogues,
  });

  @override
  List<Object?> get props => [
        name,
        description,
        role,
        traits,
        arc,
        keyDialogues,
      ];
}
