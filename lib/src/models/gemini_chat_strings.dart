import 'chat_exception.dart';

/// Every piece of text shown by the chat.
///
/// Override only what you need, for example to rename the assistant or to
/// translate the interface.
class GeminiChatStrings {
  /// Creates a set of strings. Anything left out uses the English default.
  const GeminiChatStrings({
    this.fabLabel = 'Ask Gemini',
    this.title = 'Assistant',
    this.welcomeTitle = 'How can I help?',
    this.welcomeMessage = 'Ask me anything to get started.',
    this.inputHint = 'Type a message',
    this.disclaimer = 'AI can make mistakes. Check important info.',
    this.newChat = 'New chat',
    this.close = 'Close',
    this.send = 'Send',
    this.stop = 'Stop',
    this.stopped = 'Stopped',
    this.copy = 'Copy',
    this.copied = 'Copied',
    this.retry = 'Try again',
    this.typing = 'Assistant is typing',
    this.jumpToLatest = 'Jump to latest',
    this.errorMissingKey =
        'No API key set. Create a free one at aistudio.google.com/apikey.',
    this.errorInvalidKey = 'The API key was not accepted.',
    this.errorRateLimited =
        'The request limit was reached. Wait a moment and try again.',
    this.errorModelUnavailable = 'This AI model is not available.',
    this.errorUnsupportedRegion =
        'The assistant is not available in your region.',
    this.errorOverloaded =
        'The assistant is busy right now. Try again in a moment.',
    this.errorNetwork =
        'Could not connect. Check your internet connection and try again.',
    this.errorBlocked = 'This could not be answered. Try rephrasing it.',
    this.errorUnknown = 'Something went wrong. Please try again.',
  });

  /// The label on the floating action button.
  final String fabLabel;

  /// The title at the top of the chat.
  final String title;

  /// The heading shown before the first message.
  final String welcomeTitle;

  /// The text under [welcomeTitle].
  final String welcomeMessage;

  /// The placeholder in the text field.
  final String inputHint;

  /// The note under the text field. Set it to an empty string to hide it.
  final String disclaimer;

  /// The tooltip of the button that clears the conversation.
  final String newChat;

  /// The tooltip of the button that closes the chat.
  final String close;

  /// The tooltip of the send button.
  final String send;

  /// The tooltip of the button that stops a reply.
  final String stop;

  /// Shown under a reply that the user stopped.
  final String stopped;

  /// The tooltip of the copy button.
  final String copy;

  /// The tooltip of the copy button right after copying.
  final String copied;

  /// The label of the retry button.
  final String retry;

  /// Read by screen readers while waiting for a reply.
  final String typing;

  /// The tooltip of the button that scrolls to the newest message.
  final String jumpToLatest;

  /// Shown for [ChatErrorType.missingKey].
  final String errorMissingKey;

  /// Shown for [ChatErrorType.invalidKey].
  final String errorInvalidKey;

  /// Shown for [ChatErrorType.rateLimited].
  final String errorRateLimited;

  /// Shown for [ChatErrorType.modelUnavailable].
  final String errorModelUnavailable;

  /// Shown for [ChatErrorType.unsupportedRegion].
  final String errorUnsupportedRegion;

  /// Shown for [ChatErrorType.overloaded].
  final String errorOverloaded;

  /// Shown for [ChatErrorType.network].
  final String errorNetwork;

  /// Shown for [ChatErrorType.blocked].
  final String errorBlocked;

  /// Shown for [ChatErrorType.unknown].
  final String errorUnknown;

  /// The message shown to the user for [type].
  String errorMessage(ChatErrorType type) => switch (type) {
        ChatErrorType.missingKey => errorMissingKey,
        ChatErrorType.invalidKey => errorInvalidKey,
        ChatErrorType.rateLimited => errorRateLimited,
        ChatErrorType.modelUnavailable => errorModelUnavailable,
        ChatErrorType.unsupportedRegion => errorUnsupportedRegion,
        ChatErrorType.overloaded => errorOverloaded,
        ChatErrorType.network => errorNetwork,
        ChatErrorType.blocked => errorBlocked,
        ChatErrorType.unknown => errorUnknown,
      };
}
