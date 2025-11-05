import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/script.dart';
import '../../domain/repositories/script_repository.dart';
import '../../core/errors/failures.dart';
import '../models/script_model.dart';

/// Implementación del repositorio de guiones usando Supabase
class ScriptRepositoryImpl implements ScriptRepository {
  final SupabaseClient _supabase;

  ScriptRepositoryImpl(this._supabase);

  @override
  Future<Either<Failure, List<Script>>> getScripts() async {
    try {
      final response = await _supabase
          .from('scripts')
          .select()
          .order('created_at', ascending: false);

      final scripts = (response as List)
          .map((json) => ScriptModel.fromJson(json))
          .toList();

      return Right(scripts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Script>> getScriptById(String id) async {
    try {
      final response = await _supabase
          .from('scripts')
          .select()
          .eq('id', id)
          .single();

      final script = ScriptModel.fromJson(response);
      return Right(script);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Script>> createScript(Script script) async {
    try {
      final model = ScriptModel.fromEntity(script);
      final response = await _supabase
          .from('scripts')
          .insert(model.toJson())
          .select()
          .single();

      final createdScript = ScriptModel.fromJson(response);
      return Right(createdScript);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Script>> updateScript(Script script) async {
    try {
      final model = ScriptModel.fromEntity(script);
      final response = await _supabase
          .from('scripts')
          .update(model.toJson())
          .eq('id', script.id)
          .select()
          .single();

      final updatedScript = ScriptModel.fromJson(response);
      return Right(updatedScript);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteScript(String id) async {
    try {
      await _supabase.from('scripts').delete().eq('id', id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Script>>> searchScripts(String query) async {
    try {
      final response = await _supabase
          .from('scripts')
          .select()
          .ilike('title', '%$query%')
          .order('created_at', ascending: false);

      final scripts = (response as List)
          .map((json) => ScriptModel.fromJson(json))
          .toList();

      return Right(scripts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}