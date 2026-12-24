import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_exception.dart';
import '../models/chat_message.dart';

/// The model used when none is given. It is available on the free tier.
const String defaultGeminiModel = 'gemini-3.5-flash-lite';

/// Streams replies from the Gemini REST API.
class GeminiClient {
  GeminiClient({
    required String apiKey,
    this.systemPrompt,
    this.model = defaultGeminiModel,
    this.maxOutputTokens,
    this.timeout = const Duration(seconds: 60),
    http.Client? httpClient,
  })  : _apiKey = apiKey.trim(),
        _http = httpClient ?? http.Client(),
        _ownsHttp = httpClient == null;

  final String _apiKey;
  final String? systemPrompt;
  final String model;
  final int? maxOutputTokens;

  /// How long to wait for the reply to start, and between two pieces of it.
  final Duration timeout;

  final http.Client _http;
  final bool _ownsHttp;

  void close() {
    if (_ownsHttp) _http.close();
  }

  /// Streams the reply to [history], which must end with a user message.
  ///
  /// Cancelling the subscription aborts the request. Errors are always
  /// [ChatException]s.
  Stream<String> reply(List<ChatMessage> history) {
    final abort = Completer<void>();
    void abortRequest() {
      if (!abort.isCompleted) abort.complete();
    }

    late final StreamController<String> out;
    out = StreamController<String>(
      onListen: () async {
        try {
          await _stream(history, abort.future, (text) {
            if (!abort.isCompleted) out.add(text);
          });
        } catch (error) {
          if (!abort.isCompleted) out.addError(_toChatException(error));
        } finally {
          abortRequest();
          unawaited(out.close());
        }
      },
      onCancel: abortRequest,
    );
    return out.stream;
  }

  Future<void> _stream(
    List<ChatMessage> history,
    Future<void> abortTrigger,
    void Function(String text) onText,
  ) async {
    if (_apiKey.isEmpty) throw const ChatException(ChatErrorType.missingKey);

    final request = http.AbortableRequest(
      'POST',
      Uri.https(
        'generativelanguage.googleapis.com',
        '/v1beta/models/$model:streamGenerateContent',
        {'alt': 'sse'},
      ),
      abortTrigger: abortTrigger,
    )
      ..headers['content-type'] = 'application/json'
      ..headers['x-goog-api-key'] = _apiKey
      ..body = jsonEncode(_body(history));

    final response = await _http.send(request).timeout(timeout);
    if (response.statusCode != 200) {
      final body = await response.stream.bytesToString().timeout(timeout);
      throw _errorFromResponse(response.statusCode, body);
    }

    var receivedText = false;
    final lines = response.stream
        .timeout(timeout)
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data.isEmpty) continue;
      final json = jsonDecode(data) as Map<String, dynamic>;

      final error = json['error'];
      if (error is Map<String, dynamic>) {
        throw _errorFromResponse((error['code'] as num?)?.toInt() ?? 0, data);
      }
      final feedback = json['promptFeedback'] as Map<String, dynamic>?;
      if (feedback?['blockReason'] != null) {
        throw ChatException(
          ChatErrorType.blocked,
          'Prompt blocked: ${feedback!['blockReason']}',
        );
      }

      final candidates = json['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) continue;
      final candidate = candidates.first as Map<String, dynamic>;
      final content = candidate['content'] as Map<String, dynamic>?;
      for (final part in (content?['parts'] as List<dynamic>?) ?? const []) {
        final text = (part as Map<String, dynamic>)['text'];
        if (part['thought'] == true || text is! String || text.isEmpty) {
          continue;
        }
        receivedText = true;
        onText(text);
      }

      final reason = candidate['finishReason'];
      if (_blockedReasons.contains(reason)) {
        throw ChatException(ChatErrorType.blocked, 'Reply blocked: $reason');
      }
    }
    if (!receivedText) {
      throw const ChatException(ChatErrorType.unknown, 'The reply was empty.');
    }
  }

  static const _blockedReasons = {
    'SAFETY',
    'RECITATION',
    'BLOCKLIST',
    'PROHIBITED_CONTENT',
    'SPII',
  };

  Map<String, dynamic> _body(List<ChatMessage> history) {
    // Unanswered questions leave several user messages in a row. They are sent
    // as one turn so that turns always alternate.
    final contents = <Map<String, dynamic>>[];
    for (final message in history) {
      final role = message.isUser ? 'user' : 'model';
      final part = {'text': message.text};
      if (contents.isNotEmpty && contents.last['role'] == role) {
        (contents.last['parts'] as List).add(part);
      } else {
        contents.add({
          'role': role,
          'parts': [part],
        });
      }
    }

    final prompt = systemPrompt?.trim() ?? '';
    return {
      if (prompt.isNotEmpty)
        'systemInstruction': {
          'parts': [
            {'text': prompt},
          ],
        },
      'contents': contents,
      if (maxOutputTokens != null)
        'generationConfig': {'maxOutputTokens': maxOutputTokens},
    };
  }

  static ChatException _toChatException(Object error) => switch (error) {
        ChatException() => error,
        TimeoutException() ||
        http.ClientException() =>
          ChatException(ChatErrorType.network, '$error'),
        _ => ChatException(ChatErrorType.unknown, '$error'),
      };

  ChatException _errorFromResponse(int statusCode, String body) {
    var message = '';
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>;
      message = error['message'] as String? ?? '';
    } catch (_) {
      // Not a Gemini error, for example a proxy's HTML page.
    }
    final type = switch (statusCode) {
      400 when body.contains('API_KEY_INVALID') => ChatErrorType.invalidKey,
      400 when message.contains('location is not supported') =>
        ChatErrorType.unsupportedRegion,
      401 || 403 => ChatErrorType.invalidKey,
      404 => ChatErrorType.modelUnavailable,
      429 => ChatErrorType.rateLimited,
      >= 500 => ChatErrorType.overloaded,
      _ => ChatErrorType.unknown,
    };
    // Google repeats the key in some messages, and details end up in logs.
    if (_apiKey.isNotEmpty) message = message.replaceAll(_apiKey, '<key>');
    return ChatException(type, 'HTTP $statusCode $message'.trim());
  }
}
