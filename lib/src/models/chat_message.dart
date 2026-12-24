import 'chat_exception.dart';

/// The state of a [ChatMessage].
enum ChatMessageStatus {
  /// The reply is still being written.
  streaming,

  /// The message is complete.
  done,

  /// The user stopped the reply before it finished.
  stopped,

  /// The reply failed. See [ChatMessage.error].
  failed,
}

/// A single message in the conversation.
class ChatMessage {
  /// Creates a [ChatMessage].
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.status = ChatMessageStatus.done,
    this.error,
  });

  /// Identifies the message within its conversation.
  final String id;

  /// The message text. Replies may contain markdown.
  final String text;

  /// Whether the user wrote this message, as opposed to the assistant.
  final bool isUser;

  /// The current state of the message.
  final ChatMessageStatus status;

  /// Why the reply failed, when [status] is [ChatMessageStatus.failed].
  final ChatErrorType? error;

  /// Returns a copy with the given fields replaced.
  ChatMessage copyWith({
    String? text,
    ChatMessageStatus? status,
    ChatErrorType? error,
  }) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      isUser: isUser,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}
