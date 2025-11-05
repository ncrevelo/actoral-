import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/script.dart';
import '../../data/repositories/script_repository_impl.dart';
import '../../domain/repositories/script_repository.dart';

// Provider para el repositorio de scripts
final scriptRepositoryProvider = Provider<ScriptRepository>((ref) {
  return ScriptRepositoryImpl(Supabase.instance.client);
});

// Provider para obtener todos los scripts
final scriptsProvider = FutureProvider<List<Script>>((ref) async {
  final repository = ref.watch(scriptRepositoryProvider);
  final result = await repository.getScripts();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (scripts) => scripts,
  );
});

// Provider para buscar scripts
final searchScriptsProvider = FutureProvider.family((ref, String query) {
  final repository = ref.watch(scriptRepositoryProvider);
  return repository.searchScripts(query);
});

// Provider para un script específico
final scriptProvider = FutureProvider.family((ref, String id) {
  final repository = ref.watch(scriptRepositoryProvider);
  return repository.getScriptById(id);
});