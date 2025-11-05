import 'package:dartz/dartz.dart';
import '../entities/recording.dart';
import '../../core/errors/failures.dart';

/// Repositorio para operaciones con grabaciones
abstract class RecordingRepository {
  /// Obtener todas las grabaciones
  Future<Either<Failure, List<Recording>>> getRecordings();

  /// Obtener grabaciones por guión
  Future<Either<Failure, List<Recording>>> getRecordingsByScript(String scriptId);

  /// Obtener grabaciones por personaje
  Future<Either<Failure, List<Recording>>> getRecordingsByCharacter(String characterId);

  /// Obtener una grabación por ID
  Future<Either<Failure, Recording>> getRecordingById(String id);

  /// Crear una nueva grabación
  Future<Either<Failure, Recording>> createRecording(Recording recording);

  /// Actualizar una grabación
  Future<Either<Failure, Recording>> updateRecording(Recording recording);

  /// Eliminar una grabación
  Future<Either<Failure, void>> deleteRecording(String id);

  /// Buscar grabaciones por título
  Future<Either<Failure, List<Recording>>> searchRecordings(String query);
}