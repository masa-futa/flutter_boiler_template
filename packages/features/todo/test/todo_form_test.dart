import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/todo.dart';

void main() {
  testWidgets('reports title/message changes and submit', (tester) async {
    String? titleValue;
    String? messageValue;
    var submitted = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoForm(
            onTitleChanged: (value) => titleValue = value,
            onMessageChanged: (value) => messageValue = value,
            hasError: false,
            onSubmit: () => submitted = true,
          ),
        ),
      ),
    );

    final textFields = find.byType(TextField);
    await tester.enterText(textFields.first, 'title');
    await tester.enterText(textFields.last, 'message');

    expect(titleValue, 'title');
    expect(messageValue, 'message');

    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(submitted, isTrue);
  });

  testWidgets('shows an error view when hasError is true', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoForm(
            onTitleChanged: (value) {},
            onMessageChanged: (value) {},
            hasError: true,
            onSubmit: () {},
          ),
        ),
      ),
    );

    expect(find.text('エラーが発生しました。'), findsOneWidget);
  });
}
