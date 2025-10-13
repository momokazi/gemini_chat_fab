library gemini_chat_fab;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'src/controllers/chat_controller.dart';
import 'src/views/chat_page.dart';

/// The main class for initializing and accessing the Gemini Chat package.
class GeminiChat {
  /// Initializes the Gemini Chat service.
  ///
  /// This must be called once, typically in `main()`, before using the package.
  /// The [apiKey] is your Google AI API key for the Gemini model.
  static void init({required String apiKey}) {
    // Use permanent: false so the controller is disposed when not in use.
    // The package will re-initialize it if needed.
    Get.put(ChatController(apiKey: apiKey));
  }
}

/// A floating action button that launches the Gemini chat interface.
///
/// Place this in the `floatingActionButton` property of a `Scaffold`.
class GeminiChatFab extends StatelessWidget {
  const GeminiChatFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      icon: const Icon(Icons.chat_bubble_outline_rounded),
      label: const Text('Ask Gemini'),
      onPressed: () {
        // Show the chat page in a modal bottom sheet for a clean UX
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) => const FractionallySizedBox(
            heightFactor: 0.9, // Occupy 90% of the screen height
            child: ChatPage(),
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