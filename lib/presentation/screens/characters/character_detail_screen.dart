import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/remote/gemini_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/character.dart';

class CharacterDetailScreen extends ConsumerStatefulWidget {
  final Character character;

  const CharacterDetailScreen({
    super.key,
    required this.character,
  });

  @override
  ConsumerState<CharacterDetailScreen> createState() =>
      _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends ConsumerState<CharacterDetailScreen> {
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
          text: 'Analizando el personaje "${widget.character.name}"...',
          isFromUser: false,
          isLoading: true,
        ),
      );
    });

    try {

      final response = await _geminiService.chatAboutCharacter(
        characterName: widget.character.name,
        characterDescription: widget.character.description,
        characterRole: widget.character.role,
        characterTraits: widget.character.traits,
        emotionalRange: widget.character.emotionalRange,
        userMessage:
            'Dame un análisis detallado sobre este personaje, incluyendo su psicología, motivaciones y cómo podría interpretarlo un actor.',
      );

      setState(() {
        _messages.removeLast();
        _messages.add(
          ChatMessage(
            text: response,
            isFromUser: false,
          ),
        );
      });
    } catch (e) {
      setState(() {
        _messages.removeLast();
        _messages.add(
          ChatMessage(
            text: 'Error al analizar el personaje: ${e.toString()}',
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
      final response = await _geminiService.chatAboutCharacter(
        characterName: widget.character.name,
        characterDescription: widget.character.description,
        characterRole: widget.character.role,
        characterTraits: widget.character.traits,
        emotionalRange: widget.character.emotionalRange,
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
        title: Text(widget.character.name),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Character info header
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.characterColor.withValues(alpha: 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.character.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'Rol: ${widget.character.role}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    if (widget.character.scriptTitle != null)
                      Chip(
                        label: Text(widget.character.scriptTitle!),
                        backgroundColor: AppColors.scriptColor.withValues(alpha: 0.2),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.character.description,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ...widget.character.traits.map(
                      (trait) => Chip(
                        label: Text(trait),
                        labelStyle: const TextStyle(fontSize: 12),
                        backgroundColor:
                            AppColors.characterColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Chat messages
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
                      AppColors.characterColor,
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
                hintText: 'Pregunta sobre el personaje...',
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
            backgroundColor: AppColors.characterColor,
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

  const ChatBubble({required this.message, super.key});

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
                AppColors.characterColor,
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
                    ? AppColors.characterColor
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
