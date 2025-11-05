import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../../core/errors/failures.dart';
import '../models/character_model.dart';

/// Implementación del repositorio de personajes usando Supabase
class CharacterRepositoryImpl implements CharacterRepository {
  final SupabaseClient _supabase;

  CharacterRepositoryImpl(this._supabase);

  @override
  Future<Either<Failure, List<Character>>> getCharacters() async {
    try {
      final response = await _supabase
          .from('characters')
          .select()
          .order('created_at', ascending: false);

      final characters = (response as List)
          .map((json) => CharacterModel.fromJson(json))
          .toList();

      return Right(characters);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Character>>> getCharactersByScript(String scriptId) async {
    try {
      final response = await _supabase
          .from('characters')
          .select()
          .eq('script_id', scriptId)
          .order('created_at', ascending: false);

      final characters = (response as List)
          .map((json) => CharacterModel.fromJson(json))
          .toList();

      return Right(characters);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Character>> getCharacterById(String id) async {
    try {
      final response = await _supabase
          .from('characters')
          .select()
          .eq('id', id)
          .single();

      final character = CharacterModel.fromJson(response);
      return Right(character);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Character>> createCharacter(Character character) async {
    try {
      final model = CharacterModel.fromEntity(character);
      final response = await _supabase
          .from('characters')
          .insert(model.toJson())
          .select()
          .single();

      final createdCharacter = CharacterModel.fromJson(response);
      return Right(createdCharacter);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Character>> updateCharacter(Character character) async {
    try {
      final model = CharacterModel.fromEntity(character);
      final response = await _supabase
          .from('characters')
          .update(model.toJson())
          .eq('id', character.id)
          .select()
          .single();

      final updatedCharacter = CharacterModel.fromJson(response);
      return Right(updatedCharacter);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCharacter(String id) async {
    try {
      await _supabase.from('characters').delete().eq('id', id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Character>>> searchCharacters(String query) async {
    try {
      final response = await _supabase
          .from('characters')
          .select()
          .ilike('name', '%$query%')
          .order('created_at', ascending: false);

      final characters = (response as List)
          .map((json) => CharacterModel.fromJson(json))
          .toList();

      return Right(characters);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}