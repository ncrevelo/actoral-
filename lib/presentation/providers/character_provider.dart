import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/character.dart';
import '../../data/repositories/character_repository_impl.dart';
import '../../domain/repositories/character_repository.dart';

// Provider para el repositorio de characters
final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return CharacterRepositoryImpl(Supabase.instance.client);
});

// Provider para obtener todos los characters
final charactersProvider = FutureProvider<List<Character>>((ref) async {
  final repository = ref.watch(characterRepositoryProvider);
  final result = await repository.getCharacters();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (characters) => characters,
  );
});

// Provider para characters por script
final charactersByScriptProvider = FutureProvider.family((ref, String scriptId) {
  final repository = ref.watch(characterRepositoryProvider);
  return repository.getCharactersByScript(scriptId);
});

// Provider para buscar characters
final searchCharactersProvider = FutureProvider.family((ref, String query) {
  final repository = ref.watch(characterRepositoryProvider);
  return repository.searchCharacters(query);
});

// Provider para un character específico
final characterProvider = FutureProvider.family((ref, String id) {
  final repository = ref.watch(characterRepositoryProvider);
  return repository.getCharacterById(id);
});