import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../data/datasources/remote/gemini_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/recording.dart';

class RecordingDetailScreen extends ConsumerStatefulWidget {
  final Recording recording;
  final String? characterName;
  final String? scriptContext;

  const RecordingDetailScreen({
    super.key,
    required this.recording,
    this.characterName,
    this.scriptContext,
  });

  @override
  ConsumerState<RecordingDetailScreen> createState() =>
      _RecordingDetailScreenState();
}

class _RecordingDetailScreenState extends ConsumerState<RecordingDetailScreen> {
  late AudioPlayer _audioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isLoading = true;
  Map<String, dynamic>? _feedback;
  late final GeminiService _geminiService;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _geminiService = GeminiService();
    _initializeAudio();
    _loadFeedback();
  }

  Future<void> _initializeAudio() async {
    try {
      _audioPlayer.onDurationChanged.listen((d) {
        setState(() => _duration = d);
      });

      _audioPlayer.onPositionChanged.listen((p) {
        setState(() => _position = p);
      });

      _audioPlayer.onPlayerStateChanged.listen((state) {
        setState(() => _isPlaying = state == PlayerState.playing);
      });
    } catch (e) {
      debugPrint('Error initializing audio: $e');
    }
  }

  Future<void> _loadFeedback() async {
    if (widget.recording.aiFeedback != null) {
      try {
        _feedback = {
          'overallImpression': widget.recording.aiFeedback,
          'confidenceScore': widget.recording.confidenceScore ?? 0,
        };
        if (!mounted) return;
        setState(() => _isLoading = false);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final feedback = await _geminiService.analyzeRecording(
        recordingTitle: widget.recording.title,
        characterName: widget.characterName ?? 'No especificado',
        scriptContext: widget.scriptContext ?? 'No especificado',
      );

      if (!mounted) return;
      setState(() {
        _feedback = feedback;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feedback = {'overallImpression': 'Error: ${e.toString()}'};
        _isLoading = false;
      });
    }
  }

  Future<void> _playAudio() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(UrlSource(widget.recording.filePath));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al reproducir: ${e.toString()}')),
      );
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recording.title),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Player controls
            Container(
              padding: const EdgeInsets.all(24),
              color: AppColors.rehearsalColor.withValues(alpha: 0.1),
              child: Column(
                children: [
                  Icon(
                    Icons.mic,
                    size: 64,
                    color: AppColors.rehearsalColor,
                  ),
                  const SizedBox(height: 24),
                  // Play button
                  FloatingActionButton(
                    onPressed: _playAudio,
                    backgroundColor: AppColors.rehearsalColor,
                    child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  ),
                  const SizedBox(height: 16),
                  // Progress bar
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                    ),
                    child: Slider(
                      value: _position.inSeconds.toDouble(),
                      max: _duration.inSeconds.toDouble(),
                      onChanged: (value) async {
                        await _audioPlayer
                            .seek(Duration(seconds: value.toInt()));
                      },
                      activeColor: AppColors.rehearsalColor,
                    ),
                  ),
                  // Time display
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(_position)),
                        Text(_formatDuration(_duration)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Recording info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información de la Grabación',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow('Título', widget.recording.title),
                  _buildInfoRow(
                    'Duración',
                    '${widget.recording.durationSeconds ~/ 60}:${(widget.recording.durationSeconds % 60).toString().padLeft(2, '0')}',
                  ),
                  _buildInfoRow(
                    'Grabado',
                    widget.recording.recordedAt.toString().split('.')[0],
                  ),
                  if (widget.characterName != null)
                    _buildInfoRow('Personaje', widget.characterName!),
                  if (widget.recording.confidenceScore != null)
                    _buildInfoRow(
                      'Calificación',
                      '${widget.recording.confidenceScore!.toStringAsFixed(1)}%',
                    ),
                ],
              ),
            ),
            const Divider(),
            // Feedback section
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.rehearsalColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Analizando grabación...'),
                  ],
                ),
              )
            else if (_feedback != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feedback de IA',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (_feedback!['overallImpression'] != null)
                      _buildFeedbackSection(
                        'Impresión General',
                        _feedback!['overallImpression'],
                      ),
                    if (_feedback!['emotionalConnection'] != null)
                      _buildFeedbackSection(
                        'Conexión Emocional',
                        _feedback!['emotionalConnection'],
                      ),
                    if (_feedback!['diction'] != null)
                      _buildFeedbackSection(
                        'Dicción y Entonación',
                        _feedback!['diction'],
                      ),
                    if (_feedback!['strengths'] != null)
                      _buildListSection(
                        'Fortalezas',
                        List<String>.from(_feedback!['strengths'] as List),
                      ),
                    if (_feedback!['areasForImprovement'] != null)
                      _buildListSection(
                        'Áreas para Mejorar',
                        List<String>.from(_feedback!['areasForImprovement'] as List),
                      ),
                    if (_feedback!['specificAdvice'] != null)
                      _buildFeedbackSection(
                        'Consejos Específicos',
                        _feedback!['specificAdvice'],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
