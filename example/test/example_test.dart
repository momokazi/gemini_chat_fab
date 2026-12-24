import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_chat_fab/gemini_chat_fab.dart';
import 'package:gemini_chat_fab_example/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('works in a material_ui app and uses its colors', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.byType(GeminiChatFab));
    await tester.pumpAndSettle();
    expect(find.text('What are we playing?'), findsOneWidget);

    await tester.tap(find.text('Recommend a relaxing game'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);

    final scheme = Theme.of(tester.element(find.byType(HomePage))).colorScheme;
    final question = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Recommend a relaxing game'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (question.decoration as BoxDecoration).color,
      scheme.primaryContainer,
    );
  });

  testWidgets('explains how to fix a missing bridge', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(floatingActionButton: GeminiChatFab(apiKey: '')),
      ),
    );
    expect(
      tester.takeException().toString(),
      contains('MaterialUiCompatibilityBridge'),
    );
  });
}
