import 'package:gemini_chat_fab/gemini_chat_fab.dart';
import 'package:material_ui/material_ui.dart';

// Optional: flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
const _keyFromCommandLine = String.fromEnvironment('GEMINI_API_KEY');

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Chat FAB',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      // Needed in apps that use package:material_ui. Leave it out if your app
      // imports package:flutter/material.dart.
      // ignore: deprecated_member_use
      builder: (_, child) => MaterialUiCompatibilityBridge(child: child!),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _apiKey = _keyFromCommandLine;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini Chat FAB')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Paste a free key from aistudio.google.com/apikey, then tap the '
            'button. The key is only kept in memory.',
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: _apiKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Gemini API key',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _apiKey = value),
          ),
        ],
      ),
      floatingActionButton: GeminiChatFab(
        apiKey: _apiKey,
        systemPrompt: 'You are a friendly gaming expert. Keep answers short.',
        suggestions: const [
          'Recommend a relaxing game',
          'What should I play with friends?',
          'Explain what a roguelike is',
        ],
        strings: const GeminiChatStrings(
          title: 'Gaming assistant',
          welcomeTitle: 'What are we playing?',
          welcomeMessage: 'Ask me about any game.',
        ),
      ),
    );
  }
}
