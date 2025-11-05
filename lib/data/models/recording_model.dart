import 'package:hive/hive.dart';
import '../../domain/entities/recording.dart';

part 'recording_model.g.dart';

@HiveType(typeId: 4)
class RecordingModel extends Recording {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String title;

  @HiveField(2)
  @override
  final String? scriptId;

  @HiveField(3)
  @override
  final String? characterId;

  @HiveField(4)
  @override
  final String filePath;

  @HiveField(5)
  @override
  final int durationSeconds;

  @HiveField(6)
  @override
  final DateTime recordedAt;

  @HiveField(7)
  @override
  final String? aiFeedback;

  @HiveField(8)
  @override
  final double? confidenceScore;

  const RecordingModel({
    required this.id,
    required this.title,
    this.scriptId,
    this.characterId,
    required this.filePath,
    required this.durationSeconds,
    required this.recordedAt,
    this.aiFeedback,
    this.confidenceScore,
  }) : super(
          id: id,
          title: title,
          scriptId: scriptId,
          characterId: characterId,
          filePath: filePath,
          durationSeconds: durationSeconds,
          recordedAt: recordedAt,
          aiFeedback: aiFeedback,
          confidenceScore: confidenceScore,
        );

  factory RecordingModel.fromEntity(Recording recording) {
    return RecordingModel(
      id: recording.id,
      title: recording.title,
      scriptId: recording.scriptId,
      characterId: recording.characterId,
      filePath: recording.filePath,
      durationSeconds: recording.durationSeconds,
      recordedAt: recording.recordedAt,
      aiFeedback: recording.aiFeedback,
      confidenceScore: recording.confidenceScore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'script_id': scriptId,
      'character_id': characterId,
      'file_path': filePath,
      'duration_seconds': durationSeconds,
      'recorded_at': recordedAt.toIso8601String(),
      'ai_feedback': aiFeedback,
      'confidence_score': confidenceScore,
    };
  }

  factory RecordingModel.fromJson(Map<String, dynamic> json) {
    return RecordingModel(
      id: json['id'] as String,
      title: json['title'] as String,
      scriptId: json['script_id'] as String?,
      characterId: json['character_id'] as String?,
      filePath: json['file_path'] as String,
      durationSeconds: json['duration_seconds'] as int,
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      aiFeedback: json['ai_feedback'] as String?,
      confidenceScore: (json['confidence_score'] as num?)?.toDouble(),
    );
  }
}
