import 'package:flutter/material.dart';
import 'package:gemini_chat_fab/gemini_chat_fab.dart'; // <-- Import your package

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the package with the API key
  GeminiChat.init(apiKey: 'YOUR_GEMINI_API_KEY_HERE');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Awesome App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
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
        title: const Text('My App Homepage'),
      ),
      body: const Center(
        child: Text('Welcome to my application!'),
      ),
      // Use the widget from your package here!
      floatingActionButton: const GeminiChatFab(),
    );
  }
}