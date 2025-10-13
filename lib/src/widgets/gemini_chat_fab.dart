import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/chat_controller.dart';
import '../views/chat_page.dart';

class GeminiChatFab extends StatelessWidget {
  final String apiKey;

  const GeminiChatFab({
    super.key,
    required this.apiKey,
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
          builder: (modalContext) => ChangeNotifierProvider(
            create: (_) => ChatController(apiKey: apiKey)..initialize(),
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