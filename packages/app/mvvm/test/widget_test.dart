import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mvvm/screen/home/home_screen.dart';
import 'package:todo/todo.dart';

class _FakeTodoList extends TodoList {
  _FakeTodoList(this._todos);

  final List<TodoItem> _todos;

  @override
  Future<List<TodoItem>> build() async => _todos;
}

void main() {
  testWidgets('HomeScreen renders todos from todoListProvider',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todoListProvider.overrideWith(
            () => _FakeTodoList([
              TodoItem(id: 1, title: 'title', message: 'message', done: false),
            ]),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('title'), findsOneWidget);
    expect(find.text('message'), findsOneWidget);
  });

  testWidgets('HomeScreen shows empty message when there are no todos',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todoListProvider.overrideWith(() => _FakeTodoList([])),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('There is no todo list'), findsOneWidget);
  });
}
