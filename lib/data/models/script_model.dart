import 'package:hive/hive.dart';
import '../../domain/entities/script.dart';

part 'script_model.g.dart';

@HiveType(typeId: 0)
class ScriptModel extends Script {
  @override
  @HiveField(0)
  final String id;

  @override
  @HiveField(1)
  final String title;

  @override
  @HiveField(2)
  final String? author;

  @override
  @HiveField(3)
  final String filePath;

  @override
  @HiveField(4)
  final String? content;

  @override
  @HiveField(5)
  final DateTime createdAt;

  @override
  @HiveField(6)
  final DateTime? analyzedAt;

  @override
  @HiveField(7)
  final ScriptAnalysisModel? analysis;

  const ScriptModel({
    required this.id,
    required this.title,
    this.author,
    required this.filePath,
    this.content,
    required this.createdAt,
    this.analyzedAt,
    this.analysis,
  }) : super(
          id: id,
          title: title,
          author: author,
          filePath: filePath,
          content: content,
          createdAt: createdAt,
          analyzedAt: analyzedAt,
          analysis: analysis,
        );

  factory ScriptModel.fromEntity(Script script) {
    return ScriptModel(
      id: script.id,
      title: script.title,
      author: script.author,
      filePath: script.filePath,
      content: script.content,
      createdAt: script.createdAt,
      analyzedAt: script.analyzedAt,
      analysis: script.analysis != null
          ? ScriptAnalysisModel.fromEntity(script.analysis!)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'file_path': filePath,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'analyzed_at': analyzedAt?.toIso8601String(),
      'analysis': analysis?.toJson(),
    };
  }

  factory ScriptModel.fromJson(Map<String, dynamic> json) {
    return ScriptModel(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      filePath: json['file_path'] ?? json['filePath'],
      content: json['content'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt']),
      analyzedAt:
          (json['analyzed_at'] ?? json['analyzedAt']) != null ? DateTime.parse((json['analyzed_at'] ?? json['analyzedAt'])) : null,
      analysis: json['analysis'] != null
          ? ScriptAnalysisModel.fromJson(json['analysis'])
          : null,
    );
  }
}

@HiveType(typeId: 1)
class ScriptAnalysisModel extends ScriptAnalysis {
  @override
  @HiveField(0)
  final String summary;

  @override
  @HiveField(1)
  final List<CharacterInfoModel> characters;

  @override
  @HiveField(2)
  final String genre;

  @override
  @HiveField(3)
  final String tone;

  @override
  @HiveField(4)
  final List<String> themes;

  @override
  @HiveField(5)
  final Map<String, String> insights;

  const ScriptAnalysisModel({
    required this.summary,
    required this.characters,
    required this.genre,
    required this.tone,
    required this.themes,
    required this.insights,
  }) : super(
          summary: summary,
          characters: characters,
          genre: genre,
          tone: tone,
          themes: themes,
          insights: insights,
        );

  factory ScriptAnalysisModel.fromEntity(ScriptAnalysis analysis) {
    return ScriptAnalysisModel(
      summary: analysis.summary,
      characters: analysis.characters
          .map((c) => CharacterInfoModel.fromEntity(c))
          .toList(),
      genre: analysis.genre,
      tone: analysis.tone,
      themes: analysis.themes,
      insights: analysis.insights,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'characters': characters.map((c) => c.toJson()).toList(),
      'genre': genre,
      'tone': tone,
      'themes': themes,
      'insights': insights,
    };
  }

  factory ScriptAnalysisModel.fromJson(Map<String, dynamic> json) {
    return ScriptAnalysisModel(
      summary: json['summary'],
      characters: (json['characters'] as List)
          .map((c) => CharacterInfoModel.fromJson(c))
          .toList(),
      genre: json['genre'],
      tone: json['tone'],
      themes: List<String>.from(json['themes']),
      insights: Map<String, String>.from(json['insights']),
    );
  }
}

@HiveType(typeId: 2)
class CharacterInfoModel extends CharacterInfo {
  @override
  @HiveField(0)
  final String name;

  @override
  @HiveField(1)
  final String description;

  @override
  @HiveField(2)
  final String role;

  @override
  @HiveField(3)
  final List<String> traits;

  @override
  @HiveField(4)
  final String arc;

  @override
  @HiveField(5)
  final List<String> keyDialogues;

  const CharacterInfoModel({
    required this.name,
    required this.description,
    required this.role,
    required this.traits,
    required this.arc,
    required this.keyDialogues,
  }) : super(
          name: name,
          description: description,
          role: role,
          traits: traits,
          arc: arc,
          keyDialogues: keyDialogues,
        );

  factory CharacterInfoModel.fromEntity(CharacterInfo info) {
    return CharacterInfoModel(
      name: info.name,
      description: info.description,
      role: info.role,
      traits: info.traits,
      arc: info.arc,
      keyDialogues: info.keyDialogues,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'role': role,
      'traits': traits,
      'arc': arc,
      'keyDialogues': keyDialogues,
    };
  }

  factory CharacterInfoModel.fromJson(Map<String, dynamic> json) {
    return CharacterInfoModel(
      name: json['name'],
      description: json['description'],
      role: json['role'],
      traits: List<String>.from(json['traits']),
      arc: json['arc'],
      keyDialogues: List<String>.from(json['keyDialogues']),
    );
  }
}
