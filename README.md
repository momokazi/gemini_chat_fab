# Gemini Chat FAB

Add an AI chat assistant to your Flutter app with one widget and a free Gemini API key.

<p>
  <img src="screenshots/welcome.png" width="250" alt="Welcome screen with suggested questions">
  <img src="screenshots/chat.png" width="250" alt="Chat with a formatted reply">
  <img src="screenshots/dark.png" width="250" alt="Chat in dark mode">
</p>

- Replies appear as they are written, with markdown, tables and code
- Stop, retry and copy
- Follows your app's colors, in light and dark mode
- All text can be changed or translated
- Works on Android, iOS, web, macOS, Windows and Linux

## Get started

**1. Get a free key** from [Google AI Studio](https://aistudio.google.com/apikey).

**2. Add the package**

```bash
flutter pub add gemini_chat_fab
```

**3. Add the button**

```dart
import 'package:gemini_chat_fab/gemini_chat_fab.dart';

Scaffold(
  floatingActionButton: const GeminiChatFab(
    apiKey: String.fromEnvironment('GEMINI_API_KEY'),
    systemPrompt: 'You are a friendly cooking assistant.',
  ),
)
```

**4. Run your app with the key**

```bash
flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
```

### Platform setup

- **Apps that use `package:material_ui`** (the default for new Flutter projects): add Flutter's bridge to your `MaterialApp`, so the chat can use your theme.

  ```dart
  MaterialApp(
    builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
  )
  ```

- **Android:** release builds need this in `android/app/src/main/AndroidManifest.xml`, above `<application>`:

  ```xml
  <uses-permission android:name="android.permission.INTERNET"/>
  ```

- **macOS:** add `com.apple.security.network.client` to both `.entitlements` files.

## Before you publish your app

- **Your key can be extracted.** Anything compiled into an app can be read by others, including values from `--dart-define`. This is fine for trying things out, demos and internal tools. For a public app, keep the key on a server and use [your own backend](#use-your-own-backend).
- **The free tier has limits.** All your users share the limit of your key. Google may also use free tier content to improve its products, so don't use it for private data. See [pricing](https://ai.google.dev/gemini-api/docs/pricing).

## Customize

```dart
GeminiChatFab(
  apiKey: apiKey,
  model: 'gemini-3.5-flash-lite',
  icon: const Icon(Icons.restaurant),
  suggestions: const ['What can I cook with eggs?', 'Plan a quick dinner'],
  strings: const GeminiChatStrings(
    fabLabel: 'Ask the chef',
    title: 'Chef',
    welcomeTitle: 'What are we cooking?',
  ),
  keepHistory: false, // Start fresh each time the chat is opened.
  onLinkTap: (url) => launchUrl(Uri.parse(url)), // With package:url_launcher.
)
```

Not every model is free. Check the [pricing page](https://ai.google.dev/gemini-api/docs/pricing) before you change `model`.

### Open the chat from anywhere

Create a `ChatController`, keep it in your state and dispose it when you are done.

```dart
final controller = ChatController(apiKey: apiKey);

ListTile(
  title: const Text('Help'),
  onTap: () => showGeminiChat(context, controller: controller),
)
```

### Use your own backend

`ChatController.custom` accepts any function that returns the reply as a stream of text. Use it to call your server, or a different AI.

```dart
final controller = ChatController.custom(
  responder: (history) => myServer.streamReply(
    [for (final message in history) (message.isUser, message.text)],
  ),
);

GeminiChatFab.withController(controller: controller)
```

Throw a `ChatException` to show a specific error, such as `ChatErrorType.rateLimited`.
