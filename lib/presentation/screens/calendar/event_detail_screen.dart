import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/remote/gemini_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/event.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final Event event;

  const EventDetailScreen({
    super.key,
    required this.event,
  });

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  late final GeminiService _geminiService;
  Map<String, dynamic>? _analysis;
  bool _isLoading = true;
  final List<Map<String, String>> _messages = [];
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  String _eventTypeToString(EventType type) {
    switch (type) {
      case EventType.audition:
        return 'audition';
      case EventType.rehearsal:
        return 'rehearsal';
      case EventType.performance:
        return 'performance';
      case EventType.callback:
        return 'callback';
      case EventType.other:
        return 'other';
    }
  }

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    try {
      final analysis = await _geminiService.analyzeEvent(
        eventTitle: widget.event.title,
        eventType: _eventTypeToString(widget.event.type),
        eventDescription: widget.event.description ?? 'No hay descripción',
        eventDateTime: widget.event.dateTime,
      );

      if (!mounted) return;
      setState(() {
        _analysis = analysis;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _analysis = {'eventAnalysis': 'Error al analizar el evento: ${e.toString()}'};
        _isLoading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add({'role': 'user', 'content': userMessage});
      _isSending = true;
    });

    try {
      final response = await _geminiService.chatAboutEvent(
        eventTitle: widget.event.title,
        eventType: _eventTypeToString(widget.event.type),
        eventDescription: widget.event.description ?? 'No hay descripción',
        userMessage: userMessage,
      );

      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'assistant', 'content': response});
        _isSending = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'assistant', 'content': 'Error: ${e.toString()}'});
        _isSending = false;
      });
    }
  }

  String _getEventTypeIcon(String type) {
    switch (type) {
      case 'audition':
        return '🎤';
      case 'rehearsal':
        return '🎭';
      case 'performance':
        return '🎉';
      case 'callback':
        return '📞';
      default:
        return '📅';
    }
  }

  String _getEventTypeLabel(String type) {
    switch (type) {
      case 'audition':
        return 'Audición';
      case 'rehearsal':
        return 'Ensayo';
      case 'performance':
        return 'Presentación';
      case 'callback':
        return 'Callback';
      default:
        return 'Evento';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event.title),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Event Header
                        Container(
                          padding: const EdgeInsets.all(24),
                          color: AppColors.calendarColor.withValues(alpha: 0.1),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    _getEventTypeIcon(_eventTypeToString(widget.event.type)),
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _getEventTypeLabel(_eventTypeToString(widget.event.type)),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.event.title,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${widget.event.dateTime.day}/${widget.event.dateTime.month}/${widget.event.dateTime.year} a las ${widget.event.dateTime.hour}:${widget.event.dateTime.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Analysis Section
                        if (_analysis != null) ...[
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Análisis de IA',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                if (_analysis!['eventAnalysis'] != null)
                                  _buildSection(
                                    'Análisis del Evento',
                                    _analysis!['eventAnalysis'],
                                  ),
                                if (_analysis!['mentalPreparation'] != null)
                                  _buildSection(
                                    'Preparación Mental',
                                    _analysis!['mentalPreparation'],
                                  ),
                                if (_analysis!['clothingAndPresentation'] != null)
                                  _buildSection(
                                    'Vestuario y Presentación',
                                    _analysis!['clothingAndPresentation'],
                                  ),
                                if (_analysis!['preparationSteps'] != null)
                                  _buildListSection(
                                    'Pasos de Preparación',
                                    List<String>.from(_analysis!['preparationSteps'] as List),
                                  ),
                                if (_analysis!['possibleQuestions'] != null)
                                  _buildListSection(
                                    'Posibles Preguntas',
                                    List<String>.from(_analysis!['possibleQuestions'] as List),
                                  ),
                                if (_analysis!['confidenceBooster'] != null)
                                  _buildSection(
                                    'Motivación y Confianza',
                                    _analysis!['confidenceBooster'],
                                  ),
                              ],
                            ),
                          ),
                        ],

                        const Divider(),

                        // Chat History
                        if (_messages.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Conversación',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                ..._messages.map((msg) {
                                  final isUser = msg['role'] == 'user';
                                  return Align(
                                    alignment: isUser
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isUser
                                            ? AppColors.calendarColor
                                            : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.of(context).size.width * 0.8,
                                      ),
                                      child: Text(
                                        msg['content']!,
                                        style: TextStyle(
                                          color: isUser ? Colors.white : Colors.black,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Chat Input
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: 'Pregunta sobre el evento...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          enabled: !_isSending,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FloatingActionButton(
                        mini: true,
                        onPressed: _isSending ? null : _sendMessage,
                        backgroundColor: AppColors.calendarColor,
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSection(String title, String content) {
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
