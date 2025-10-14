import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/chat_controller.dart';
import '../views/chat_page.dart';

/// A floating action button that launches the Gemini chat interface.
///
/// Place this in the `floatingActionButton` property of a `Scaffold`.
/// Requires a [apiKey] for the Gemini API.
class GeminiChatFab extends StatelessWidget {
  /// The API key for the Google Gemini model, obtained from Google AI Studio.
  final String apiKey;

  /// An optional instruction that defines the chatbot's role and personality.
  final String? systemPrompt;

  /// Creates a `GeminiChatFab` widget.
  const GeminiChatFab({
    super.key,
    required this.apiKey,
    this.systemPrompt,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      icon: const Icon(Icons.chat_bubble_outline_rounded),
      label: const Text('Ask Gemini'),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          // The provider is scoped to the modal sheet, so the chat state
          // is self-contained and disposed when the sheet is closed.
          builder: (modalContext) => ChangeNotifierProvider(
            create: (_) =>
                ChatController(apiKey: apiKey, systemPrompt: systemPrompt)
                  ..initialize(),
            child: const FractionallySizedBox(
              heightFactor: 0.9,
              child: ChatPage(),
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAliasWithSaveLayer,
        );
      },
    );
  }
}
