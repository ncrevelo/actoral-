import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../../domain/entities/script.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/script_provider.dart';
import 'script_analysis_screen.dart';

class ScriptsScreen extends ConsumerWidget {
  const ScriptsScreen({super.key});

  Future<String> _extractScriptContent(Uint8List bytes, String filePath) async {
    final lower = filePath.toLowerCase();

    if (lower.endsWith('.txt') || lower.endsWith('.md')) {
      return String.fromCharCodes(bytes);
    } else if (lower.endsWith('.pdf')) {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final extractedText = extractor.extractText();
      document.dispose();

      if (extractedText.trim().isEmpty) {
        throw Exception('No se pudo extraer texto del PDF. El archivo puede estar vacío o protegido.');
      }

      return extractedText;
    } else {
      throw Exception('Tipo de archivo no soportado. Sube un .txt, .md o .pdf');
    }
  }

  void _analyzeScript(
    BuildContext context,
    Script script,
    String scriptContent,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScriptAnalysisScreen(
          script: script,
          scriptContent: scriptContent,
        ),
      ),
    );
  }

  Future<void> _uploadScript(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.allowedScriptExtensions,
    );

    if (result == null || result.files.isEmpty) return;

    final picked = result.files.first;

    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final uuid = const Uuid().v4();
      final fileName = '${uuid}_${picked.name}';
      final bucket = AppConstants.supabaseStorageBucket;
      final storagePath = fileName;

      Uint8List? bytes = picked.bytes;
      if (bytes == null && picked.path != null) {
        bytes = await File(picked.path!).readAsBytes();
      }

      if (bytes == null) throw Exception('No se pudieron leer los bytes del archivo');

      final supabase = Supabase.instance.client;

      try {
        await supabase.storage.from(bucket).list();
      } catch (_) {
        if (!context.mounted) return;
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Error de Storage'),
            content: const Text('No se puede acceder al bucket. Verifica la configuración en Supabase.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      try {
        await supabase.storage.from(bucket).uploadBinary(
          storagePath,
          bytes,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: true,
          ),
        );
      } catch (_) {
        if (!context.mounted) return;
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Error de permisos Storage'),
            content: const Text('Fallo al subir el archivo. Verifica las policies o la configuración del bucket en Supabase.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final script = Script(
        id: uuid,
        title: picked.name,
        author: null,
        filePath: storagePath,
        content: null,
        createdAt: DateTime.now(),
        analyzedAt: null,
        analysis: null,
      );

      final repository = ref.read(scriptRepositoryProvider);
      final resultCreate = await repository.createScript(script);
      resultCreate.fold(
        (failure) => throw Exception(failure.toString()),
        (s) => null,
      );

      if (!context.mounted) return;
      Navigator.of(context).pop();
      ref.invalidate(scriptsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guión subido correctamente')),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error al subir guión'),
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

  Future<void> _deleteScript(
    BuildContext context,
    Script script,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar guión'),
        content: Text('¿Estás seguro de que deseas eliminar "${script.title}"?'),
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
      final supabase = Supabase.instance.client;
      final bucket = AppConstants.supabaseStorageBucket;

      await supabase.storage.from(bucket).remove([script.filePath]);

      final repository = ref.read(scriptRepositoryProvider);
      await repository.deleteScript(script.id);

      if (!context.mounted) return;
      ref.invalidate(scriptsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guión eliminado correctamente')),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final scriptsAsync = ref.watch(scriptsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('📜 ${AppStrings.scriptsTab}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implementar búsqueda
            },
          ),
        ],
      ),
      body: scriptsAsync.when(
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
                onPressed: () => ref.invalidate(scriptsProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (scripts) {
          if (scripts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 100,
                    color: AppColors.scriptColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.noScripts,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sube tu primer guión para analizarlo con IA',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _uploadScript(context, ref),
                    icon: const Icon(Icons.upload_file),
                    label: const Text(AppStrings.uploadScript),
                    style: ElevatedButton.styleFrom(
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
            itemCount: scripts.length,
            itemBuilder: (context, index) {
              final script = scripts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(script.title),
                  subtitle: script.author != null ? Text('Por ${script.author}') : null,
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      if (script.analyzedAt == null)
                        PopupMenuItem(
                          onTap: () async {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(child: CircularProgressIndicator()),
                            );

                            try {
                              final supabase = Supabase.instance.client;
                              final bucket = AppConstants.supabaseStorageBucket;
                              final storagePath = script.filePath;

                              final signedUrl = await supabase.storage.from(bucket).createSignedUrl(storagePath, 60);
                              final resp = await http.get(Uri.parse(signedUrl));
                              if (resp.statusCode != 200) {
                                throw Exception('No se pudo descargar el archivo (status ${resp.statusCode})');
                              }

                              if (!context.mounted) return;
                              Navigator.of(context).pop();

                              final scriptContent = await _extractScriptContent(resp.bodyBytes, storagePath);
                              if (!context.mounted) return;
                              _analyzeScript(context, script, scriptContent);
                            } catch (e) {
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Error al analizar'),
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
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow, size: 16),
                              SizedBox(width: 8),
                              Text('Analizar'),
                            ],
                          ),
                        ),
                      PopupMenuItem(
                        onTap: () => _deleteScript(context, script, ref),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Eliminar', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    child: const Icon(Icons.more_vert),
                  ),
                  onTap: () async {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      final supabase = Supabase.instance.client;
                      final bucket = AppConstants.supabaseStorageBucket;
                      final storagePath = script.filePath;

                      final signedUrl = await supabase.storage.from(bucket).createSignedUrl(storagePath, 60);
                      final resp = await http.get(Uri.parse(signedUrl));
                      if (resp.statusCode != 200) {
                        throw Exception('No se pudo descargar el archivo (status ${resp.statusCode})');
                      }

                      if (context.mounted) {
                        Navigator.of(context).pop();
                        final scriptContent = await _extractScriptContent(resp.bodyBytes, storagePath);
                        if (context.mounted) {
                          _analyzeScript(context, script, scriptContent);
                        }
                      }
                    } catch (e) {
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Error al analizar'),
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
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'upload_script_fab',
        onPressed: () => _uploadScript(context, ref),
        backgroundColor: AppColors.scriptColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
