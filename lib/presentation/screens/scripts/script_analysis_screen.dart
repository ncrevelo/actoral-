import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/remote/gemini_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/script.dart';

class ScriptAnalysisScreen extends ConsumerStatefulWidget {
  final Script script;
  final String scriptContent;

  const ScriptAnalysisScreen({
    super.key,
    required this.script,
    required this.scriptContent,
  });

  @override
  ConsumerState<ScriptAnalysisScreen> createState() =>
      _ScriptAnalysisScreenState();
}

class _ScriptAnalysisScreenState extends ConsumerState<ScriptAnalysisScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  late final GeminiService _geminiService;

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService();
    _addInitialAnalysis();
  }

  void _addInitialAnalysis() async {
    setState(() {
      _messages.add(
        ChatMessage(
          text: 'Analizando tu guión...',
          isFromUser: false,
          isLoading: true,
        ),
      );
    });

    try {
      final analysis = await _geminiService.analyzeScript(widget.scriptContent);
      final analysisText = analysis['rawResponse'] ?? analysis.toString();

      setState(() {
        _messages.removeLast();
        _messages.add(
          ChatMessage(
            text: analysisText,
            isFromUser: false,
          ),
        );
      });
    } catch (e) {
      setState(() {
        _messages.removeLast();
        _messages.add(
          ChatMessage(
            text: 'Error al analizar el guión: ${e.toString()}',
            isFromUser: false,
            isError: true,
          ),
        );
      });
    }
  }

  void _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    _messageController.clear();

    setState(() {
      _messages.add(
        ChatMessage(
          text: message,
          isFromUser: true,
        ),
      );
      _isLoading = true;
    });

    try {
      final response = await _geminiService.chatAboutScript(
        scriptContent: widget.scriptContent,
        userMessage: message,
      );

      setState(() {
        _messages.add(
          ChatMessage(
            text: response,
            isFromUser: false,
          ),
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(
          ChatMessage(
            text: 'Error: ${e.toString()}',
            isFromUser: false,
            isError: true,
          ),
        );
        _isLoading = false;
      });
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
        title: Text(widget.script.title),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return ChatBubble(message: message);
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.scriptColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Procesando...'),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              enabled: !_isLoading,
              decoration: InputDecoration(
                hintText: 'Pregunta sobre el guión...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (value) {
                if (!_isLoading) {
                  _sendMessage(value);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            mini: true,
            onPressed: _isLoading
                ? null
                : () => _sendMessage(_messageController.text),
            backgroundColor: AppColors.scriptColor,
            child: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isFromUser;
  final bool isLoading;
  final bool isError;

  ChatMessage({
    required this.text,
    required this.isFromUser,
    this.isLoading = false,
    this.isError = false,
  });
}

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.scriptColor,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment:
            message.isFromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: message.isFromUser
                    ? AppColors.scriptColor
                    : (message.isError ? Colors.red : Colors.grey[300]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: message.isFromUser ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
