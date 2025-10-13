import 'package:flutter/material.dart';
// Import your package!
import 'package:gemini_chat_fab/gemini_chat_fab.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the package with your API key
  GeminiChat.init(apiKey: 'YOUR_GEMINI_API_KEY_HERE');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Chat FAB Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Package Demo'),
      ),
      body: const Center(
        child: Text('Press the FAB to start a chat!'),
      ),
      // Use the widget from your package here! ✅
      floatingActionButton: const GeminiChatFab(),
    );
  }
}