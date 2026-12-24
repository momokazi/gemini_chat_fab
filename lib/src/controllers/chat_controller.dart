import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../gemini/gemini_client.dart';
import '../models/chat_exception.dart';
import '../models/chat_message.dart';

/// Produces the reply to a conversation, piece by piece.
///
/// `history` holds the conversation so far and ends with the user's newest
/// message. Each event is added to the end of the reply.
typedef ChatResponder = Stream<String> Function(List<ChatMessage> history);

/// Holds a conversation and fetches the replies.
///
/// `GeminiChatFab` creates one for you. Create your own to read the messages,
/// to send messages from code, or to use another backend.
class ChatController extends ChangeNotifier {
  /// Creates a controller that talks directly to the Gemini API.
  ///
  /// [apiKey] is a key from https://aistudio.google.com/apikey. The default
  /// [model] works with a free key.
  factory ChatController({
    required String apiKey,
    String? systemPrompt,
    String model = defaultGeminiModel,
    int? maxOutputTokens,
    http.Client? httpClient,
  }) {
    final client = GeminiClient(
      apiKey: apiKey,
      systemPrompt: systemPrompt,
      model: model,
      maxOutputTokens: maxOutputTokens,
      httpClient: httpClient,
    );
    return ChatController._(client.reply, client.close);
  }

  /// Creates a controller that gets its replies from [responder].
  ///
  /// Use this to call your own server, so the API key stays out of the app.
  ChatController.custom({required ChatResponder responder})
      : this._(responder, null);

  ChatController._(this._responder, this._onDispose);

  final ChatResponder _responder;
  final VoidCallback? _onDispose;

  final List<ChatMessage> _messages = [];
  StreamSubscription<String>? _subscription;
  Completer<void>? _replyDone;
  int _nextId = 0;
  bool _disposed = false;

  /// The messages in the conversation, oldest first.
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  /// Whether a reply is being written.
  bool get isResponding => _replyDone != null;

  /// Whether the last reply can be requested again with [retry].
  bool get canRetry =>
      !isResponding &&
      _messages.isNotEmpty &&
      (_messages.last.status == ChatMessageStatus.failed ||
          _messages.last.status == ChatMessageStatus.stopped);

  /// Sends [text] and completes when the reply has ended.
  ///
  /// Does nothing if [text] is blank or a reply is still being written.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isResponding || _disposed) return;
    _messages.add(ChatMessage(id: _newId(), text: trimmed, isUser: true));
    await _requestReply();
  }

  /// Requests the last reply again after it failed or was stopped.
  Future<void> retry() async {
    if (!canRetry || _disposed) return;
    _messages.removeLast();
    await _requestReply();
  }

  /// Stops the reply that is being written and keeps the text so far.
  void stop() {
    if (!isResponding) return;
    _finishReply(ChatMessageStatus.stopped);
  }

  /// Removes all messages and starts a new conversation.
  void clearChat() {
    if (_disposed) return;
    _endSubscription();
    _messages.clear();
    notifyListeners();
  }

  Future<void> _requestReply() {
    final history = [
      for (final message in _messages)
        if (message.isUser ||
            (message.text.isNotEmpty &&
                message.status != ChatMessageStatus.failed))
          message,
    ];
    _messages.add(
      ChatMessage(
        id: _newId(),
        text: '',
        isUser: false,
        status: ChatMessageStatus.streaming,
      ),
    );
    final done = _replyDone = Completer<void>();
    notifyListeners();

    final buffer = StringBuffer();
    try {
      _subscription = _responder(List.unmodifiable(history)).listen(
        (text) {
          buffer.write(text);
          _messages.last = _messages.last.copyWith(text: buffer.toString());
          notifyListeners();
        },
        onError: _failReply,
        onDone: () => buffer.isEmpty
            ? _failReply(
                const ChatException(ChatErrorType.unknown, 'Empty reply.'),
              )
            : _finishReply(ChatMessageStatus.done),
        cancelOnError: true,
      );
    } catch (error) {
      _failReply(error);
    }
    return done.future;
  }

  void _failReply(Object error) {
    if (kDebugMode) debugPrint('gemini_chat_fab: $error');
    _finishReply(
      ChatMessageStatus.failed,
      error is ChatException ? error.type : ChatErrorType.unknown,
    );
  }

  void _finishReply(ChatMessageStatus status, [ChatErrorType? error]) {
    if (!isResponding) return;
    _messages.last = _messages.last.copyWith(status: status, error: error);
    _endSubscription();
    notifyListeners();
  }

  void _endSubscription() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _replyDone?.complete();
    _replyDone = null;
  }

  String _newId() => '${_nextId++}';

  @override
  void dispose() {
    _disposed = true;
    _endSubscription();
    _onDispose?.call();
    super.dispose();
  }
}
