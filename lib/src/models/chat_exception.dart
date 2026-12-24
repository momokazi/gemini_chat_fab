/// The reason a reply could not be completed.
enum ChatErrorType {
  /// No API key was provided.
  missingKey,

  /// The API key was rejected.
  invalidKey,

  /// The per-minute or per-day request limit was reached.
  rateLimited,

  /// The model does not exist or is not available to this key.
  modelUnavailable,

  /// The Gemini API is not offered in the user's region.
  unsupportedRegion,

  /// The service is temporarily overloaded or down.
  overloaded,

  /// The request timed out or the device is offline.
  network,

  /// The prompt or the reply was stopped by a safety filter.
  blocked,

  /// Anything else.
  unknown,
}

/// An error raised while generating a reply.
///
/// Throw this from a custom `ChatResponder` to show a specific error message.
class ChatException implements Exception {
  /// Creates a [ChatException].
  const ChatException(this.type, [this.details]);

  /// What went wrong. Decides which message the user sees.
  final ChatErrorType type;

  /// Technical details for developers. Never shown in the chat.
  final String? details;

  @override
  String toString() =>
      'ChatException(${type.name}${details == null ? '' : ': $details'})';
}
