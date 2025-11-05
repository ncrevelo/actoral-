import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/recording.dart';
import '../../domain/repositories/recording_repository.dart';
import '../../core/errors/failures.dart';
import '../models/recording_model.dart';

/// Implementación del repositorio de grabaciones usando Supabase
class RecordingRepositoryImpl implements RecordingRepository {
  final SupabaseClient _supabase;

  RecordingRepositoryImpl(this._supabase);

  @override
  Future<Either<Failure, List<Recording>>> getRecordings() async {
    try {
      final response = await _supabase
          .from('recordings')
          .select()
          .order('recorded_at', ascending: false);

      final recordings = (response as List)
          .map((json) => RecordingModel.fromJson(json))
          .toList();

      return Right(recordings);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Recording>>> getRecordingsByScript(String scriptId) async {
    try {
      final response = await _supabase
          .from('recordings')
          .select()
          .eq('script_id', scriptId)
          .order('recorded_at', ascending: false);

      final recordings = (response as List)
          .map((json) => RecordingModel.fromJson(json))
          .toList();

      return Right(recordings);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Recording>>> getRecordingsByCharacter(String characterId) async {
    try {
      final response = await _supabase
          .from('recordings')
          .select()
          .eq('character_id', characterId)
          .order('recorded_at', ascending: false);

      final recordings = (response as List)
          .map((json) => RecordingModel.fromJson(json))
          .toList();

      return Right(recordings);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Recording>> getRecordingById(String id) async {
    try {
      final response = await _supabase
          .from('recordings')
          .select()
          .eq('id', id)
          .single();

      final recording = RecordingModel.fromJson(response);
      return Right(recording);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Recording>> createRecording(Recording recording) async {
    try {
      final model = RecordingModel.fromEntity(recording);
      final response = await _supabase
          .from('recordings')
          .insert(model.toJson())
          .select()
          .single();

      final createdRecording = RecordingModel.fromJson(response);
      return Right(createdRecording);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Recording>> updateRecording(Recording recording) async {
    try {
      final model = RecordingModel.fromEntity(recording);
      final response = await _supabase
          .from('recordings')
          .update(model.toJson())
          .eq('id', recording.id)
          .select()
          .single();

      final updatedRecording = RecordingModel.fromJson(response);
      return Right(updatedRecording);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecording(String id) async {
    try {
      await _supabase.from('recordings').delete().eq('id', id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Recording>>> searchRecordings(String query) async {
    try {
      final response = await _supabase
          .from('recordings')
          .select()
          .ilike('title', '%$query%')
          .order('recorded_at', ascending: false);

      final recordings = (response as List)
          .map((json) => RecordingModel.fromJson(json))
          .toList();

      return Right(recordings);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}