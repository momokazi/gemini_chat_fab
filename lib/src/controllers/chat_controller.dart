import 'dart:async';
import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/message.dart';

class ChatController extends GetxController {
  final String apiKey; // <-- Add this
  ChatController({required this.apiKey}); // <-- Add constructor

  final messages = <Message>[].obs;
  final isTyping = false.obs;

  final promptControllerText = ''.obs;

  final _scrollToBottom = true.obs; // signal for UI to scroll

  ChatSession? _chat;
  late final GenerativeModel _model;

  bool get shouldScrollToBottom => _scrollToBottom.value;
  void markScrolled() => _scrollToBottom.value = false;

  @override
  void onInit() {
    super.onInit();
    // The API key is now passed via the constructor
    if (apiKey.isEmpty) {
      messages.add(
        Message(
          id: 'sys-no-key',
          text:
              'Error: The Gemini API key provided during initialization is empty.',
          isUser: false,
        ),
      );
      return; // Stop initialization if no key
    }
    _model = GenerativeModel(
      model: 'gemini-2.5-flash', // Updated to a more recent model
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
        Content.text(
          "You are a helpful, concise assistant. Use markdown for structure when helpful.",
        ),
      ],
    );

    messages.add(
      Message(
        id: 'welcome',
        text:
            "Hi! I'm Gemini. Ask me anything—I'll respond with helpful answers. ✨",
        isUser: false,
      ),
    );
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _chat == null) return;

    // Add user message
    final userMsg = Message(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
    );
    messages.add(userMsg);

    // Prepare assistant placeholder for streaming
    final botId = 'b-${DateTime.now().microsecondsSinceEpoch}';
    var botMsg = Message(id: botId, text: '', isUser: false);
    messages.add(botMsg);
    isTyping.value = true;
    _scrollToBottom.value = true;

    try {
      // Stream tokens
      final stream = _chat!.sendMessageStream(Content.text(trimmed));
      final buffer = StringBuffer();
      await for (final chunk in stream) {
        final partText = chunk.text;
        if (partText != null && partText.isNotEmpty) {
          buffer.write(partText);
          // Update last bot message
          final idx = messages.indexWhere((m) => m.id == botId);
          if (idx != -1) {
            botMsg = botMsg.copyWith(text: buffer.toString());
            messages[idx] = botMsg;
            messages.refresh();
            _scrollToBottom.value = true;
          }
        }
      }
    } catch (e) {
      // Show error in the placeholder message
      final idx = messages.indexWhere((m) => m.id == botId);
      if (idx != -1) {
        messages[idx] = messages[idx].copyWith(
          text:
              'Sorry, I ran into an error processing that. Try again.\n\nDetails: $e',
        );
      }
    } finally {
      isTyping.value = false;
      _scrollToBottom.value = true;
    }
  }

  void clearChat() {
    messages.clear();
    messages.add(
      Message(
        id: 'cleared',
        text: 'Chat cleared. How can I help next?',
        isUser: false,
      ),
    );
    _chat = _model.startChat();
  }
}
