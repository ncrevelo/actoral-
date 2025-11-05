import 'package:dartz/dartz.dart';
import '../entities/script.dart';
import '../../core/errors/failures.dart';

/// Repositorio para operaciones con guiones
abstract class ScriptRepository {
  /// Obtener todos los guiones
  Future<Either<Failure, List<Script>>> getScripts();

  /// Obtener un guión por ID
  Future<Either<Failure, Script>> getScriptById(String id);

  /// Crear un nuevo guión
  Future<Either<Failure, Script>> createScript(Script script);

  /// Actualizar un guión
  Future<Either<Failure, Script>> updateScript(Script script);

  /// Eliminar un guión
  Future<Either<Failure, void>> deleteScript(String id);

  /// Buscar guiones por título
  Future<Either<Failure, List<Script>>> searchScripts(String query);
}