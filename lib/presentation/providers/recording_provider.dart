import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/recording.dart';
import '../../data/repositories/recording_repository_impl.dart';
import '../../domain/repositories/recording_repository.dart';

// Provider para el repositorio de recordings
final recordingRepositoryProvider = Provider<RecordingRepository>((ref) {
  return RecordingRepositoryImpl(Supabase.instance.client);
});

// Provider para obtener todas las recordings
final recordingsProvider = FutureProvider<List<Recording>>((ref) async {
  final repository = ref.watch(recordingRepositoryProvider);
  final result = await repository.getRecordings();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (recordings) => recordings,
  );
});

// Provider para recordings por script
final recordingsByScriptProvider = FutureProvider.family((ref, String scriptId) {
  final repository = ref.watch(recordingRepositoryProvider);
  return repository.getRecordingsByScript(scriptId);
});

// Provider para recordings por character
final recordingsByCharacterProvider = FutureProvider.family((ref, String characterId) {
  final repository = ref.watch(recordingRepositoryProvider);
  return repository.getRecordingsByCharacter(characterId);
});

// Provider para buscar recordings
final searchRecordingsProvider = FutureProvider.family((ref, String query) {
  final repository = ref.watch(recordingRepositoryProvider);
  return repository.searchRecordings(query);
});

// Provider para una recording específica
final recordingProvider = FutureProvider.family((ref, String id) {
  final repository = ref.watch(recordingRepositoryProvider);
  return repository.getRecordingById(id);
});