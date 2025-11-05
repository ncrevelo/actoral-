import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/event.dart';
import '../../data/repositories/event_repository_impl.dart';
import '../../domain/repositories/event_repository.dart';

// Provider para el repositorio de events
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(Supabase.instance.client);
});

// Provider para obtener todos los events
final eventsProvider = FutureProvider<List<Event>>((ref) async {
  final repository = ref.watch(eventRepositoryProvider);
  try {
    final result = await repository.getEvents()
        .timeout(const Duration(seconds: 10));
    return result.fold(
      (failure) => throw Exception(failure.message),
      (events) => events,
    );
  } catch (e) {
    // Retornar lista vacía en caso de timeout o error para evitar bloqueos
    return [];
  }
});

// Provider para events en un rango de fechas
final eventsInRangeProvider = FutureProvider.family((ref, ({DateTime start, DateTime end}) range) {
  final repository = ref.watch(eventRepositoryProvider);
  return repository.getEventsInRange(range.start, range.end);
});

// Provider para events por tipo
final eventsByTypeProvider = FutureProvider.family((ref, EventType type) {
  final repository = ref.watch(eventRepositoryProvider);
  return repository.getEventsByType(type);
});

// Provider para un event específico
final eventProvider = FutureProvider.family((ref, String id) {
  final repository = ref.watch(eventRepositoryProvider);
  return repository.getEventById(id);
});