import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/recording.dart';
import '../../providers/recording_provider.dart';
import 'recording_detail_screen.dart';
import 'audio_recording_screen.dart';

class RehearsalsScreen extends ConsumerStatefulWidget {
  const RehearsalsScreen({super.key});

  @override
  ConsumerState<RehearsalsScreen> createState() => _RehearsalsScreenState();
}

class _RehearsalsScreenState extends ConsumerState<RehearsalsScreen> {
  late final SupabaseClient _supabase;

  @override
  void initState() {
    super.initState();
    _supabase = Supabase.instance.client;
  }

  Future<void> _recordAudio() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => const AudioRecordingScreen(),
      ),
    );

    if (result == null) return;

    final recordingFile = File(result['path'] as String);
    final fileName = '${const Uuid().v4()}_${DateTime.now().millisecondsSinceEpoch}.m4a';

    try {
      await _supabase.storage
          .from('Rehearsals')
          .upload(fileName, recordingFile);

      final fileUrl = _supabase.storage
          .from('Rehearsals')
          .getPublicUrl(fileName);

      if (!mounted) return;

      _showRecordingDialog(fileUrl, fileName, result['duration'] as Duration);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al subir grabación: ${e.toString()}')),
      );
    }
  }

  Future<void> _uploadVideoRecording() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result == null) return;

      final file = File(result.files.single.path!);
      final fileName = '${const Uuid().v4()}_${result.files.single.name}';

      await _supabase.storage
          .from('Rehearsals')
          .upload(fileName, file);

      final fileUrl = _supabase.storage
          .from('Rehearsals')
          .getPublicUrl(fileName);

      if (!mounted) return;

      _showRecordingDialog(fileUrl, fileName, Duration.zero);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al subir video: ${e.toString()}')),
      );
    }
  }

  void _showRecordingDialog(String fileUrl, String fileName, Duration duration) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar Grabación'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Título de la Grabación',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Por favor ingresa un título'),
                  ),
                );
                return;
              }

              final recording = Recording(
                id: const Uuid().v4(),
                title: titleController.text.trim(),
                filePath: fileUrl,
                durationSeconds: duration.inSeconds,
                recordedAt: DateTime.now(),
              );

              final repository = ref.read(recordingRepositoryProvider);
              final result = await repository.createRecording(recording);

              if (!context.mounted) return;
              Navigator.of(context).pop();

              result.fold(
                (failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${failure.toString()}')),
                  );
                },
                (_) {
                  ref.invalidate(recordingsProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Grabación guardada correctamente'),
                    ),
                  );
                },
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRecording(
    BuildContext context,
    Recording recording,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar grabación'),
        content: Text(
            '¿Estás seguro de que deseas eliminar \"${recording.title}\"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repository = ref.read(recordingRepositoryProvider);
      await repository.deleteRecording(recording.id);

      if (!context.mounted) return;
      ref.invalidate(recordingsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Grabación eliminada correctamente')),
      );
    } catch (e) {
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error al eliminar'),
          content: Text(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingsAsync = ref.watch(recordingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎤 ${AppStrings.rehearsalsTab}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              // TODO: Ver historial
            },
          ),
        ],
      ),
      body: recordingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(recordingsProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (recordings) {
          if (recordings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.mic_none,
                    size: 100,
                    color: AppColors.rehearsalColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.noRecordings,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Graba tus ensayos y recibe feedback de IA',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _recordAudio,
                    icon: const Icon(Icons.fiber_manual_record),
                    label: const Text('Grabar Audio'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.rehearsalColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _uploadVideoRecording,
                    icon: const Icon(Icons.videocam),
                    label: const Text('Subir Video'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.rehearsalColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: recordings.length,
            itemBuilder: (context, index) {
              final recording = recordings[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.mic),
                  title: Text(recording.title),
                  subtitle: Text('${recording.durationSeconds ~/ 60}:${(recording.durationSeconds % 60).toString().padLeft(2, '0')} min'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        onTap: () async {
                          await Future.delayed(const Duration(milliseconds: 100));
                          if (!context.mounted) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  RecordingDetailScreen(recording: recording),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_arrow, size: 16),
                            SizedBox(width: 8),
                            Text('Ver Feedback'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        onTap: () => _deleteRecording(context, recording, ref),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Eliminar',
                                style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    child: const Icon(Icons.more_vert),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RecordingDetailScreen(recording: recording),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_recording_fab',
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) => Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.fiber_manual_record),
                    title: const Text('Grabar Audio'),
                    onTap: () {
                      Navigator.pop(context);
                      _recordAudio();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.videocam),
                    title: const Text('Subir Video'),
                    onTap: () {
                      Navigator.pop(context);
                      _uploadVideoRecording();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: AppColors.rehearsalColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
