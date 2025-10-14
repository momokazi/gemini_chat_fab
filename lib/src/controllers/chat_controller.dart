import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/message.dart';

/// Manages the state and logic for the chat interface.
///
/// This includes handling messages, interacting with the Gemini API,
/// and notifying listeners of state changes.
class ChatController extends ChangeNotifier {
  /// The API key for the Google Gemini model.
  final String apiKey;

  /// The initial instruction that defines the chatbot's role.
  final String? systemPrompt;

  /// A sensible default prompt if none is provided.
  static const _defaultPrompt = "You are a helpful, concise assistant.";

  /// Creates an instance of `ChatController`.
  ///
  /// Requires an [apiKey] to communicate with the Gemini service.
  ChatController({
    required this.apiKey,
    this.systemPrompt,
  });

  final List<Message> _messages = [];
  bool _isTyping = false;
  bool _shouldScrollToBottom = true;

  /// The unmodifiable list of messages in the current chat session.
  List<Message> get messages => List.unmodifiable(_messages);

  /// A flag indicating if the model is currently generating a response.
  bool get isTyping => _isTyping;

  /// A flag used by the UI to determine if it should auto-scroll to the bottom.
  bool get shouldScrollToBottom => _shouldScrollToBottom;

  /// Marks that the UI has scrolled, preventing further auto-scrolling
  /// until a new message is added.
  void markScrolled() => _shouldScrollToBottom = false;

  late final GenerativeModel _model;
  ChatSession? _chat;

  /// Initializes the chat service, model, and the initial welcome message.
  ///
  /// Must be called before the chat UI is displayed.
  void initialize() {
    if (apiKey.isEmpty) {
      _messages.add(
        Message(
          id: 'sys-no-key',
          text: 'Error: The Gemini API key provided is empty.',
          isUser: false,
        ),
      );
      notifyListeners();
      return;
    }

    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.6,
        topK: 32,
        topP: 0.95,
        maxOutputTokens: 2048,
      ),
    );
    _chat = _model.startChat(
      history: [
        Content.text(systemPrompt ?? _defaultPrompt),
      ],
    );

    _messages.add(
      Message(
        id: 'welcome',
        text: "Hi! I'm Gemini. How can I help you today? ✨",
        isUser: false,
      ),
    );
    notifyListeners();
  }

  /// Sends a user message to the Gemini API and streams the response.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _chat == null) return;

    final userMsg = Message(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
    );
    _messages.add(userMsg);

    final botId = 'b-${DateTime.now().microsecondsSinceEpoch}';
    var botMsg = Message(id: botId, text: '', isUser: false);
    _messages.add(botMsg);

    _isTyping = true;
    _shouldScrollToBottom = true;
    notifyListeners();

    try {
      final stream = _chat!.sendMessageStream(Content.text(trimmed));
      final buffer = StringBuffer();
      await for (final chunk in stream) {
        final partText = chunk.text;
        if (partText != null && partText.isNotEmpty) {
          buffer.write(partText);
          final idx = _messages.indexWhere((m) => m.id == botId);
          if (idx != -1) {
            _messages[idx] = botMsg.copyWith(text: buffer.toString());
            _shouldScrollToBottom = true;
            notifyListeners();
          }
        }
      }
    } catch (e) {
      final idx = _messages.indexWhere((m) => m.id == botId);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          text: 'Sorry, an error occurred. Please try again.\n\nDetails: $e',
        );
      }
    } finally {
      _isTyping = false;
      _shouldScrollToBottom = true;
      notifyListeners();
    }
  }

  /// Clears all messages from the chat and starts a new session.
  void clearChat() {
    _messages.clear();
    _messages.add(
      Message(
        id: 'cleared',
        text: 'Chat cleared. How can I help next?',
        isUser: false,
      ),
    );
    _chat = _model.startChat();
    notifyListeners();
  }
}
