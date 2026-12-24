import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_chat_fab/gemini_chat_fab.dart';
import 'package:gemini_chat_fab/src/gemini/gemini_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _hello = [ChatMessage(id: '1', text: 'Hello', isUser: true)];

String _event(Object json) => 'data: ${jsonEncode(json)}\r\n\r\n';

String _textEvent(String text, {String? finishReason, bool thought = false}) =>
    _event({
      'candidates': [
        {
          'content': {
            'role': 'model',
            'parts': [
              {'text': text, if (thought) 'thought': true},
            ],
          },
          if (finishReason != null) 'finishReason': finishReason,
        },
      ],
    });

GeminiClient _client(
  Stream<List<int>> Function(http.BaseRequest request, String body) respond, {
  int status = 200,
  String apiKey = 'key',
  String? systemPrompt,
  Duration timeout = const Duration(seconds: 5),
}) =>
    GeminiClient(
      apiKey: apiKey,
      systemPrompt: systemPrompt,
      timeout: timeout,
      httpClient: MockClient.streaming((request, body) async {
        return http.StreamedResponse(
          respond(request, await body.bytesToString()),
          status,
        );
      }),
    );

GeminiClient _failing(int status, String body, {String apiKey = 'key'}) =>
    _client(
      (_, __) => Stream.value(utf8.encode(body)),
      status: status,
      apiKey: apiKey,
    );

Matcher _throwsType(ChatErrorType type) =>
    throwsA(isA<ChatException>().having((e) => e.type, 'type', type));

void main() {
  test('sends the key in a header and the prompt as an instruction', () async {
    late http.BaseRequest sent;
    late Map<String, dynamic> body;
    final client = _client(
      (request, raw) {
        sent = request;
        body = jsonDecode(raw) as Map<String, dynamic>;
        return Stream.value(utf8.encode(_textEvent('Hi')));
      },
      apiKey: ' secret\n',
      systemPrompt: 'Be brief.',
    );
    await client.reply(_hello).drain<void>();

    expect(sent.headers['x-goog-api-key'], 'secret');
    expect(sent.url.toString(), isNot(contains('secret')));
    expect(
      sent.url.path,
      '/v1beta/models/$defaultGeminiModel:streamGenerateContent',
    );
    expect(body, {
      'systemInstruction': {
        'parts': [
          {'text': 'Be brief.'},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': 'Hello'},
          ],
        },
      ],
    });
  });

  test('joins user messages in a row into one turn', () async {
    late List<dynamic> contents;
    final client = _client((_, raw) {
      contents = (jsonDecode(raw) as Map)['contents'] as List;
      return Stream.value(utf8.encode(_textEvent('Hi')));
    });
    await client.reply(const [
      ChatMessage(id: '1', text: 'a', isUser: true),
      ChatMessage(id: '2', text: 'b', isUser: true),
      ChatMessage(id: '3', text: 'c', isUser: false),
      ChatMessage(id: '4', text: 'd', isUser: true),
    ]).drain<void>();

    expect(contents.map((c) => (c as Map)['role']), ['user', 'model', 'user']);
    expect((contents.first as Map)['parts'], hasLength(2));
  });

  test('streams text that is split at any byte and skips thoughts', () async {
    final bytes = utf8.encode(
      _textEvent('hidden', thought: true) +
          _textEvent('Héllo ') +
          _textEvent('🌍', finishReason: 'STOP'),
    );
    final client =
        _client((_, __) => Stream.fromIterable(bytes.map((b) => [b])));
    expect(await client.reply(_hello).toList(), ['Héllo ', '🌍']);
  });

  final errors = {
    'invalid key': (
      400,
      '{"error":{"message":"API key not valid.",'
          '"details":[{"reason":"API_KEY_INVALID"}]}}',
      ChatErrorType.invalidKey,
    ),
    'region': (
      400,
      '{"error":{"message":"User location is not supported for the API use."}}',
      ChatErrorType.unsupportedRegion,
    ),
    'bad request': (400, '{"error":{"message":"x"}}', ChatErrorType.unknown),
    'forbidden': (403, '{}', ChatErrorType.invalidKey),
    'model': (404, '{}', ChatErrorType.modelUnavailable),
    'rate limit': (429, '{}', ChatErrorType.rateLimited),
    'overloaded': (503, '<html>', ChatErrorType.overloaded),
  };
  for (final MapEntry(key: name, value: (status, body, type))
      in errors.entries) {
    test('maps the $name error', () async {
      await expectLater(
        _failing(status, body).reply(_hello).toList(),
        _throwsType(type),
      );
    });
  }

  test('does not repeat the key in error details', () async {
    final client = _failing(
      403,
      '{"error":{"message":"Consumer secret suspended"}}',
      apiKey: 'secret',
    );
    await expectLater(
      client.reply(_hello).toList(),
      throwsA(
        isA<ChatException>()
            .having((e) => e.details, 'details', isNot(contains('secret'))),
      ),
    );
  });

  test('reports a missing key without a request', () async {
    final client = _client((_, __) => fail('sent a request'), apiKey: ' ');
    await expectLater(
      client.reply(_hello).toList(),
      _throwsType(ChatErrorType.missingKey),
    );
  });

  test('reports blocked prompts and replies', () async {
    for (final event in [
      _event({
        'promptFeedback': {'blockReason': 'SAFETY'},
      }),
      _textEvent('part', finishReason: 'SAFETY'),
    ]) {
      await expectLater(
        _client((_, __) => Stream.value(utf8.encode(event)))
            .reply(_hello)
            .drain<void>(),
        _throwsType(ChatErrorType.blocked),
      );
    }
  });

  test('reports an error sent in the middle of a reply', () async {
    final client = _client(
      (_, __) => Stream.value(
        utf8.encode(
          _textEvent('part') +
              _event({
                'error': {'code': 503, 'message': 'overloaded'},
              }),
        ),
      ),
    );
    await expectLater(
      client.reply(_hello),
      emitsInOrder([
        'part',
        emitsError(
          isA<ChatException>()
              .having((e) => e.type, 'type', ChatErrorType.overloaded),
        ),
      ]),
    );
  });

  test('reports a connection that stays silent', () async {
    final client = _client(
      (_, __) => StreamController<List<int>>().stream,
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(
      client.reply(_hello).toList(),
      _throwsType(ChatErrorType.network),
    );
  });

  test('cancelling aborts the request', () async {
    late http.BaseRequest sent;
    final client = _client((request, _) {
      sent = request;
      return StreamController<List<int>>().stream;
    });
    final subscription = client.reply(_hello).listen((_) {});
    await pumpEventQueue();
    await subscription.cancel();
    await expectLater((sent as http.Abortable).abortTrigger, completes);
  });
}
