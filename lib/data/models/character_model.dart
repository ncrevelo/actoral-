import 'package:hive/hive.dart';
import '../../domain/entities/character.dart';

part 'character_model.g.dart';

@HiveType(typeId: 3)
class CharacterModel extends Character {
  @override
  @HiveField(0)
  final String id;

  @override
  @HiveField(1)
  final String name;

  @override
  @HiveField(2)
  final String? scriptId;

  @override
  @HiveField(3)
  final String? scriptTitle;

  @override
  @HiveField(4)
  final String description;

  @override
  @HiveField(5)
  final String role;

  @override
  @HiveField(6)
  final List<String> traits;

  @override
  @HiveField(7)
  final String emotionalRange;

  @override
  @HiveField(8)
  final List<String> notes;

  @override
  @HiveField(9)
  final List<String> imagePaths;

  @override
  @HiveField(10)
  final DateTime createdAt;

  @override
  @HiveField(11)
  final DateTime? updatedAt;

  const CharacterModel({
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
  }) : super(
          id: id,
          name: name,
          scriptId: scriptId,
          scriptTitle: scriptTitle,
          description: description,
          role: role,
          traits: traits,
          emotionalRange: emotionalRange,
          notes: notes,
          imagePaths: imagePaths,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory CharacterModel.fromEntity(Character character) {
    return CharacterModel(
      id: character.id,
      name: character.name,
      scriptId: character.scriptId,
      scriptTitle: character.scriptTitle,
      description: character.description,
      role: character.role,
      traits: character.traits,
      emotionalRange: character.emotionalRange,
      notes: character.notes,
      imagePaths: character.imagePaths,
      createdAt: character.createdAt,
      updatedAt: character.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'script_id': scriptId,
      'script_title': scriptTitle,
      'description': description,
      'role': role,
      'traits': traits,
      'emotional_range': emotionalRange,
      'notes': notes,
      'image_paths': imagePaths,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      id: json['id'] as String,
      name: json['name'] as String,
      scriptId: json['script_id'] as String?,
      scriptTitle: json['script_title'] as String?,
      description: json['description'] as String,
      role: json['role'] as String,
      traits: List<String>.from(json['traits'] as List? ?? []),
      emotionalRange: json['emotional_range'] as String,
      notes: List<String>.from(json['notes'] as List? ?? []),
      imagePaths: List<String>.from(json['image_paths'] as List? ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }
}
