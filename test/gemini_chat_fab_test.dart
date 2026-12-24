import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_chat_fab/gemini_chat_fab.dart';

void main() {
  late List<StreamController<String>> replies;
  late ChatController controller;

  setUp(() {
    replies = [];
    controller = ChatController.custom(
      responder: (_) {
        replies.add(StreamController<String>());
        return replies.last.stream;
      },
    );
  });
  tearDown(() => controller.dispose());

  Widget app(Widget fab, {ThemeData? theme, TextDirection? direction}) =>
      MaterialApp(
        theme: theme,
        home: Directionality(
          textDirection: direction ?? TextDirection.ltr,
          child: Scaffold(floatingActionButton: fab),
        ),
      );

  // The typing dots never stop, so pumpAndSettle would time out during a reply.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
  }

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
  }

  Future<void> answer(WidgetTester tester, String text) async {
    replies.last.add(text);
    unawaited(replies.last.close());
    await settle(tester);
  }

  testWidgets('works with only an API key', (tester) async {
    await tester.pumpWidget(app(const GeminiChatFab(apiKey: '')));
    await open(tester);
    expect(find.text('How can I help?'), findsOneWidget);
    await send(tester, 'Hi');
    await settle(tester);
    expect(find.textContaining('aistudio.google.com/apikey'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('sends a suggestion and shows formatted text', (tester) async {
    await tester.pumpWidget(
      app(
        GeminiChatFab.withController(
          controller: controller,
          suggestions: const ['Tell me a joke'],
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('Tell me a joke'));
    await tester.pump();
    expect(find.byTooltip('Stop'), findsOneWidget);
    expect(find.bySemanticsLabel('Assistant is typing'), findsOneWidget);

    await answer(tester, 'This is **bold** ![pic](https://example.com/a.png)');
    expect(find.textContaining('This is bold', findRichText: true),
        findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byTooltip('Send'), findsOneWidget);
  });

  testWidgets('keeps the conversation when reopened, unless told not to',
      (tester) async {
    for (final keep in [true, false]) {
      await tester.pumpWidget(
        app(
          GeminiChatFab.withController(
            controller: controller,
            keepHistory: keep,
          ),
        ),
      );
      await open(tester);
      if (keep) {
        await send(tester, 'Hi');
        await answer(tester, 'Hello');
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(controller.messages, keep ? hasLength(2) : isEmpty);
    }
  });

  testWidgets('an open chat survives a changed prompt', (tester) async {
    await tester.pumpWidget(
      app(const GeminiChatFab(apiKey: '', systemPrompt: 'a')),
    );
    await open(tester);
    await tester.pumpWidget(
      app(const GeminiChatFab(apiKey: '', systemPrompt: 'b')),
    );
    await send(tester, 'Hi');
    await settle(tester);
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await open(tester);
    expect(find.text('How can I help?'), findsOneWidget);
  });

  testWidgets('copies a reply', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester
        .pumpWidget(app(GeminiChatFab.withController(controller: controller)));
    await open(tester);
    await send(tester, 'Hi');
    await answer(tester, 'Hello **you**');
    await tester.tap(find.byTooltip('Copy'));
    await tester.pump();
    expect(copied, 'Hello **you**');
    expect(find.byTooltip('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byTooltip('Copy'), findsOneWidget);
  });

  testWidgets('only passes on links when asked to', (tester) async {
    String? tapped;
    await tester.pumpWidget(
      app(
        GeminiChatFab.withController(
          controller: controller,
          onLinkTap: (url) => tapped = url,
        ),
      ),
    );
    await open(tester);
    await send(tester, 'Hi');
    await answer(tester, '[Flutter](https://flutter.dev)');
    await tester.tap(find.text('Flutter', findRichText: true).first);
    expect(tapped, 'https://flutter.dev');
  });

  testWidgets('follows the reply until the user scrolls up', (tester) async {
    await tester
        .pumpWidget(app(GeminiChatFab.withController(controller: controller)));
    await open(tester);
    await send(tester, 'Hi');
    final list = find.byType(ListView);
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;

    for (var i = 0; i < 40; i++) {
      replies.last.add('Line $i\n\n');
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await settle(tester);
    expect(position().maxScrollExtent, greaterThan(200));
    expect(position().extentAfter, lessThan(1));

    await tester.drag(list, const Offset(0, 200));
    await settle(tester);
    final before = position().pixels;
    replies.last.add('More\n\n' * 10);
    await settle(tester);
    expect(position().pixels, before);

    await tester.tap(find.byTooltip('Jump to latest'));
    await settle(tester);
    expect(position().extentAfter, lessThan(1));
    expect(find.byTooltip('Jump to latest'), findsNothing);
  });

  testWidgets('Enter sends on desktop, Shift+Enter does not', (tester) async {
    await tester
        .pumpWidget(app(GeminiChatFab.withController(controller: controller)));
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(controller.messages, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(
      controller.messages,
      defaultTargetPlatform == TargetPlatform.android ? isEmpty : isNotEmpty,
    );
  },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.linux,
      }));

  testWidgets('fits small screens, large text, dark and right-to-left',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      app(
        GeminiChatFab.withController(
          controller: controller,
          suggestions: const ['A fairly long suggestion that has to wrap'],
        ),
        theme: ThemeData.dark(),
        direction: TextDirection.rtl,
      ),
    );
    await open(tester);
    await send(tester, 'A message that is long enough to need more lines');
    replies.last.addError(const ChatException(ChatErrorType.network));
    await settle(tester);
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
