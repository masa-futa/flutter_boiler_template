import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/todo.dart';

void main() {
  testWidgets('renders title, message and handles tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: TodoListTile(
          todo: TodoItem(
            id: 1,
            title: 'title',
            message: 'message',
            done: false,
          ),
          isShowDeleteButton: false,
          onChanged: (value) {},
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.text('title'), findsOneWidget);
    expect(find.text('message'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.byType(TodoListTile));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('shows a checkbox and reports changes in delete mode', (
    tester,
  ) async {
    bool? changedValue;

    await tester.pumpWidget(
      MaterialApp(
        home: TodoListTile(
          todo: TodoItem(
            id: 1,
            title: 'title',
            message: 'message',
            done: false,
          ),
          isShowDeleteButton: true,
          onChanged: (value) => changedValue = value,
          onTap: () {},
        ),
      ),
    );

    expect(find.byType(Checkbox), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(changedValue, isTrue);
  });
}
