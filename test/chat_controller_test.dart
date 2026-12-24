import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_chat_fab/gemini_chat_fab.dart';

void main() {
  late List<StreamController<String>> replies;
  late List<List<ChatMessage>> requests;
  late ChatController controller;
  late bool disposed;

  setUp(() {
    replies = [];
    requests = [];
    disposed = false;
    controller = ChatController.custom(
      responder: (history) {
        requests.add(history);
        replies.add(StreamController<String>());
        return replies.last.stream;
      },
    );
  });
  tearDown(() {
    if (!disposed) controller.dispose();
  });

  Future<void> answer(String text) async {
    replies.last.add(text);
    unawaited(replies.last.close());
    await pumpEventQueue();
  }

  Future<void> fail(Object error) async {
    replies.last.addError(error);
    await pumpEventQueue();
  }

  test('builds the reply from its pieces', () async {
    final sent = controller.sendMessage('  Hi  ');
    expect(controller.isResponding, isTrue);
    expect(controller.messages.first.text, 'Hi');
    expect(controller.messages.last.status, ChatMessageStatus.streaming);

    replies.last.add('Hel');
    await pumpEventQueue();
    expect(controller.messages.last.text, 'Hel');
    await answer('lo');
    await sent;

    expect(controller.messages.last.text, 'Hello');
    expect(controller.messages.last.status, ChatMessageStatus.done);
    expect(controller.isResponding, isFalse);
    expect(controller.canRetry, isFalse);
  });

  test('ignores blank messages and messages during a reply', () async {
    await controller.sendMessage('   ');
    expect(controller.messages, isEmpty);
    unawaited(controller.sendMessage('one'));
    await controller.sendMessage('two');
    expect(requests, hasLength(1));
  });

  test('sends the earlier conversation along', () async {
    unawaited(controller.sendMessage('one'));
    await answer('first');
    unawaited(controller.sendMessage('two'));
    expect(requests.last.map((m) => m.text), ['one', 'first', 'two']);
  });

  test('retries a failed reply without sending the failure', () async {
    unawaited(controller.sendMessage('one'));
    replies.last.add('par');
    await fail(const ChatException(ChatErrorType.rateLimited));
    expect(controller.messages.last.error, ChatErrorType.rateLimited);
    expect(controller.canRetry, isTrue);

    unawaited(controller.retry());
    expect(requests.last.map((m) => m.text), ['one']);
    await answer('ok');
    expect(controller.messages.map((m) => m.text), ['one', 'ok']);
    expect(controller.messages.last.error, isNull);
  });

  test('treats other errors and empty replies as unknown', () async {
    unawaited(controller.sendMessage('one'));
    await fail(StateError('x'));
    expect(controller.messages.last.error, ChatErrorType.unknown);
    unawaited(controller.retry());
    await replies.last.close();
    await pumpEventQueue();
    expect(controller.messages.last.error, ChatErrorType.unknown);
  });

  test('stop keeps the text so far and cancels the reply', () async {
    final sent = controller.sendMessage('one');
    replies.last.add('partial');
    await pumpEventQueue();
    controller.stop();
    await sent;
    expect(controller.messages.last.text, 'partial');
    expect(controller.messages.last.status, ChatMessageStatus.stopped);
    expect(replies.last.hasListener, isFalse);
    expect(controller.canRetry, isTrue);
  });

  test('clearing during a reply does not bring it back', () async {
    unawaited(controller.sendMessage('one'));
    controller.clearChat();
    expect(replies.last.hasListener, isFalse);
    expect(controller.messages, isEmpty);
    unawaited(controller.sendMessage('two'));
    expect(requests.last.map((m) => m.text), ['two']);
  });

  test('disposing during a reply is safe', () async {
    unawaited(controller.sendMessage('one'));
    controller.dispose();
    disposed = true;
    replies.last.add('late');
    await pumpEventQueue();
    await controller.sendMessage('two');
    controller.stop();
    controller.clearChat();
    expect(requests, hasLength(1));
  });
}
