import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../../core/errors/failures.dart';
import '../models/event_model.dart';

/// Implementación del repositorio de eventos usando Supabase
class EventRepositoryImpl implements EventRepository {
  final SupabaseClient _supabase;

  EventRepositoryImpl(this._supabase);

  @override
  Future<Either<Failure, List<Event>>> getEvents() async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .order('date_time', ascending: true);

      final events = (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();

      return Right(events);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Event>>> getEventsInRange(DateTime start, DateTime end) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .gte('date_time', start.toIso8601String())
          .lte('date_time', end.toIso8601String())
          .order('date_time', ascending: true);

      final events = (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();

      return Right(events);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Event>> getEventById(String id) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('id', id)
          .single();

      final event = EventModel.fromJson(response);
      return Right(event);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Event>> createEvent(Event event) async {
    try {
      final model = EventModel.fromEntity(event);
      final response = await _supabase
          .from('events')
          .insert(model.toJson())
          .select()
          .single();

      final createdEvent = EventModel.fromJson(response);
      return Right(createdEvent);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Event>> updateEvent(Event event) async {
    try {
      final model = EventModel.fromEntity(event);
      final response = await _supabase
          .from('events')
          .update(model.toJson())
          .eq('id', event.id)
          .select()
          .single();

      final updatedEvent = EventModel.fromJson(response);
      return Right(updatedEvent);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEvent(String id) async {
    try {
      await _supabase.from('events').delete().eq('id', id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Event>>> getEventsByType(EventType type) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('type', type.name)
          .order('date_time', ascending: true);

      final events = (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();

      return Right(events);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}