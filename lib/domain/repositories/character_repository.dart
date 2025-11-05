import 'package:dartz/dartz.dart';
import '../entities/character.dart';
import '../../core/errors/failures.dart';

/// Repositorio para operaciones con personajes
abstract class CharacterRepository {
  /// Obtener todos los personajes
  Future<Either<Failure, List<Character>>> getCharacters();

  /// Obtener personajes por guión
  Future<Either<Failure, List<Character>>> getCharactersByScript(String scriptId);

  /// Obtener un personaje por ID
  Future<Either<Failure, Character>> getCharacterById(String id);

  /// Crear un nuevo personaje
  Future<Either<Failure, Character>> createCharacter(Character character);

  /// Actualizar un personaje
  Future<Either<Failure, Character>> updateCharacter(Character character);

  /// Eliminar un personaje
  Future<Either<Failure, void>> deleteCharacter(String id);

  /// Buscar personajes por nombre
  Future<Either<Failure, List<Character>>> searchCharacters(String query);
}