import 'package:equatable/equatable.dart';

/// Entidad de Grabación de Ensayo
class Recording extends Equatable {
  final String id;
  final String title;
  final String? scriptId;
  final String? characterId;
  final String filePath;
  final int durationSeconds;
  final DateTime recordedAt;
  final String? aiFeedback; // Feedback generado por Gemini
  final double? confidenceScore; // Puntuación de 0-100

  const Recording({
    required this.id,
    required this.title,
    this.scriptId,
    this.characterId,
    required this.filePath,
    required this.durationSeconds,
    required this.recordedAt,
    this.aiFeedback,
    this.confidenceScore,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        scriptId,
        characterId,
        filePath,
        durationSeconds,
        recordedAt,
        aiFeedback,
        confidenceScore,
      ];
}
