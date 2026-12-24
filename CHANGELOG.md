## 2.0.0

`GeminiChatFab(apiKey: ..., systemPrompt: ...)` works as before. Requires Flutter 3.27 or newer.

**New**
* Redesigned chat with a welcome screen, suggested questions and dark mode support.
* Replies show markdown: lists, tables, code and bold text.
* Stop a reply while it is being written, and retry one that failed.
* Copy button on every reply.
* The conversation is kept when the chat is closed. Set `keepHistory: false` for the old behavior.
* Choose the `model`, `icon` and `suggestions`, and change or translate all text with `strings`.
* `ChatController.custom` gets replies from your own server, so the API key stays out of the app.
* `showGeminiChat` opens the chat from any widget.
* Clear messages for an invalid key, a reached limit, no connection and more.
* On desktop, Enter sends and Shift+Enter starts a new line.

**Fixed**
* The default model is now `gemini-3.5-flash-lite`. `gemini-2.5-flash` was retired by Google.
* The system prompt is no longer lost after clearing the chat.
* Clearing the chat without an API key no longer crashes.
* Closing the chat during a reply no longer throws an error.
* A second message can no longer be sent while a reply is being written.
* The list no longer jumps down while you read earlier messages.

**Changed**
* Calls the Gemini API directly instead of using the deprecated `google_generative_ai` package.
* Removed the `google_fonts` and `provider` dependencies.
* `ChatController`: `isTyping` is now `isResponding`. Removed `initialize`, `apiKey`, `systemPrompt`, `shouldScrollToBottom` and `markScrolled`. The welcome text is no longer part of `messages`.

## 1.1.0 - 10/14/2025
* Added a ```systemPrompt``` parameter in the widget to customize the chat for any kind of App!

## 1.0.2 - 10/13/2025

* Changed gemini model.

## 1.0.1 - 10/13/2025
* Fixed documentation for score.
