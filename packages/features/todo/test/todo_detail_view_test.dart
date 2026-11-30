import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/todo.dart';

void main() {
  testWidgets('renders title, message and done state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TodoDetailView(title: 'title', message: 'message', isDone: true),
      ),
    );

    expect(find.text('タイトル'), findsOneWidget);
    expect(find.text('title'), findsOneWidget);
    expect(find.text('メッセージ'), findsOneWidget);
    expect(find.text('message'), findsOneWidget);
    expect(find.text('完了有無'), findsOneWidget);
    expect(find.text('完了'), findsOneWidget);
  });

  testWidgets('shows 未完了 when not done', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TodoDetailView(title: 'title', message: 'message', isDone: false),
      ),
    );

    expect(find.text('未完了'), findsOneWidget);
  });

  testWidgets('scrolls to the end when the message is long', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final message = List.generate(100, (i) => 'line $i').join('\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoDetailView(title: 'title', message: message, isDone: false),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    await tester.scrollUntilVisible(find.text('未完了'), 200);
    expect(find.text('未完了'), findsOneWidget);
  });
}
