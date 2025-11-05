import 'package:dartz/dartz.dart';
import '../entities/event.dart';
import '../../core/errors/failures.dart';

/// Repositorio para operaciones con eventos
abstract class EventRepository {
  /// Obtener todos los eventos
  Future<Either<Failure, List<Event>>> getEvents();

  /// Obtener eventos en un rango de fechas
  Future<Either<Failure, List<Event>>> getEventsInRange(DateTime start, DateTime end);

  /// Obtener un evento por ID
  Future<Either<Failure, Event>> getEventById(String id);

  /// Crear un nuevo evento
  Future<Either<Failure, Event>> createEvent(Event event);

  /// Actualizar un evento
  Future<Either<Failure, Event>> updateEvent(Event event);

  /// Eliminar un evento
  Future<Either<Failure, void>> deleteEvent(String id);

  /// Obtener eventos por tipo
  Future<Either<Failure, List<Event>>> getEventsByType(EventType type);
}